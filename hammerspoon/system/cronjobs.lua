local M = {} -- persist from garbage collector

local env = require("meta.environment")
local timerAt = hs.timer.doAt
local timerEverySecs = hs.timer.doEvery

---FORCE REMINDERS SYNC ON STARTUP----------------------------------------------
if U.isSystemStart() then
	print("📅 Syncing Reminders")
	hs.execute("open -g -a Reminders") -- `-g` to open in background
	U.defer({ 5, 10 }, function() U.quitApps("Reminders") end)
end

---CLOCK------------------------------------------------------------------------
-- Show clock every full hour
M.timer_clock = timerEverySecs(60, function()
	local isFullHour = os.date("%M") == "00"
	if isFullHour and not env.hasProjector() then
		local hour = tostring(os.date("%H:%M"))
		hs.alert(hour, 3) ---@diagnostic disable-line: call-non-callable
	end
end):start()

-- EMOJIFY REMINDERS------------------------------------------------------------
M.timer_reminderEmojis = timerEverySecs(3600, function()
	local task = hs.task.new
	local jobfile = "./system/cronjobs/emojify-reminders.applescript"
	M.task_reminderEmojis = task(jobfile, function(code, stdout, stderr)
		if code == 0 then return end
		local msg = U.trim(stdout .. "\n" .. stderr)
		U.notify("❌ emojify reminder failed: " .. msg)
	end):start()
end):start()

---UPTIME CHECK-----------------------------------------------------------------
M.timer_uptime = timerAt("01:30", "01d", function()
	local maxUptimeDays = 30 -- CONFIG
	local stdout = hs.execute("uptime") or ""
	local uptimeDays = tonumber(stdout:match("up (%d+) days,") or 0)
	if uptimeDays > maxUptimeDays then
		U.createReminderToday("🖥️ Uptime is over " .. maxUptimeDays .. " days")
	end
end):start()

---SLEEP TIMER------------------------------------------------------------------

local config = {
	checkIntervalMins = 10,
	timeToReactSecs = 20,
	sleeptimerAfterMins = 60,
}

-- When video app is running, check every x min if device has been idle for y
-- mins and reset to work layout.
local doEvery = hs.timer.doEvery
M.sleepTimer = doEvery(config.checkIntervalMins * 60, function()
	local userIsActive = function() return not U.userIdleForMins(config.sleeptimerAfterMins) end
	local noVideoAppRunning = not hs.fnutils.some(U.videoAndAudioApps, U.app)
	if userIsActive() or noVideoAppRunning or not env.hasProjector() then return end

	-- inform user about upcoming sleep
	local timeToReactSecs = config.timeToReactSecs
	local alertMsg = ("💤 Will sleep in %ds if idle."):format(timeToReactSecs)
	U.alertAndLog(alertMsg, timeToReactSecs)
	U.sound("Submarine")

	-- remove alert earlier if user reacted
	local halfTime = math.ceil(timeToReactSecs / 2)
	U.defer(halfTime, function()
		if userIsActive() then hs.alert.closeAll() end
	end)

	-- close if still idle, abort otherwise
	U.defer(timeToReactSecs, function()
		if userIsActive() then return end
		U.notifyOnPhone("💤 Sleep timer", "triggered at " .. os.date("%H:%M"))

		U.closeBrowserTabsWith("all")

		-- prevent the automatic quitting of audio-apps from triggering a music start
		local musicWatcher = require("apps.music").aw_music
		musicWatcher:stop()
		U.quitApps(U.videoAndAudioApps)
		U.defer(1, function() musicWatcher:start() end)
	end)
end):start()
--------------------------------------------------------------------------------
return M
