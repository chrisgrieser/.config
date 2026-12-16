_G.U = {} -- globally accessible for convenience

---SETTINGS---------------------------------------------------------------------

-- bound to capslock via Karabiner elements
U.hyper = { "cmd", "alt", "ctrl" }

-- Add path for `hs.execute()`.
-- (On system start, hammerspoon sometimes does not correctly inherit PATH.)
U.exportPath = "export PATH=/usr/local/lib:/usr/local/bin:/opt/homebrew/bin/:$PATH ; "

U.videoAndAudioApps = {
	"Zoom",
	"zoom.us", -- alternate app name for some zoom versions
	"IINA",
	"FaceTime",
	"Netflix",
	"YouTube",
	"Crunchyroll - Watch Popular Anime", -- for some reason PWA name stay in this long form
	"Prime Video",
}

---UTILS------------------------------------------------------------------------

---Differentiate code to be run on reload and code to be run on startup.
---REQUIRED dependent on the setup in `reload.lua`.
---@return boolean
---@nodiscard
function U.isSystemStart()
	local _, isReloading = hs.execute("test -f /tmp/hs-is-reloading")
	return not isReloading
end

---Whether the current time is between startHour & endHour. Also works for
---ranges that go beyond midnight, e.g. 23 to 6.
---@param startHour integer time between 0 and 24. Also accepts floats like 13.5 for 13:30
---@param endHour integer time between 0 and 24
---@return boolean isInBetween
---@nodiscard
function U.betweenTime(startHour, endHour)
	if startHour >= 24 or endHour >= 24 or startHour < 0 or endHour < 0 then
		error("⚠️ BetweenTime: Invalid time range")
	end
	local currentHour = hs.timer.localTime() / 60 / 60
	local goesBeyondMightnight = startHour > endHour
	local isInBetween
	if goesBeyondMightnight then
		isInBetween = (currentHour > startHour) or (currentHour < endHour)
	else
		isInBetween = (currentHour > startHour) and (currentHour < endHour)
	end
	return isInBetween
end

---@param str string
---@return string trimmedStr
---@nodiscard
function U.trim(str) return (str:gsub("^%s*(.-)%s*$", "%1")) end

-- CAVEAT: won't work with Chromium browsers due to bug, but works for URI schemes
---@param url string
function U.openUrlInBg(url) hs.execute(("open -g %q"):format(url)) end

---@param filePath string
---@param str string
---@param append boolean append or overwrite
function U.writeToFile(filePath, str, append)
	local mode = append and "a" or "w"
	local file, err = io.open(filePath, mode)
	if file then
		file:write(str)
		file:close()
	else
		print("Error writing to file:", err)
	end
end

function U.quitVideoApps()
	-- prevent the automatic quitting of audio-apps from triggering a music start
	local appWatcherForMusic = require("apps.music").aw_music
	appWatcherForMusic:stop()

	U.quitApps(U.videoAndAudioApps)

	U.defer(1, function() appWatcherForMusic:start() end)
end

---@param name string
---@param volume? number
function U.sound(name, volume)
	volume = volume or 0.75
	hs.sound.getByName(name):volume(volume):play() ---@diagnostic disable-line: undefined-field
end

---@param title string
function U.createReminderToday(title)
	hs.osascript.javascript(([[
		const rem = Application("Reminders");
		const today = new Date();
		const newReminder = rem.Reminder({ name: %q, alldayDueDate: today });
		rem.defaultList().reminders.push(newReminder);
		rem.quit();
	]]):format(title))
end

---Also notifies if the path is not executable
---(needed as `hs.task.new` fails if the path is not executable)
---@param path string
---@return boolean
---@nodiscard
function U.isExecutableFile(path)
	local isFile = hs.fs.attributes(path, "mode") == "file"
	if not isFile then return false end
	local permissions = hs.fs.attributes(path, "permissions") or ""
	local executable = permissions:find("x") ~= nil
	if not executable then U.notify(("❌ %q is not executable"):format(path)) end
	return executable
end

---@return boolean
---@nodiscard
function U.screenIsUnlocked()
	local _, success = hs.execute(
		'[[ "$(/usr/libexec/PlistBuddy -c "print :IOConsoleUsers:0:CGSSessionScreenIsLocked" /dev/stdin 2>/dev/null <<< "$(ioreg -n Root -d1 -a)")" != "true" ]]'
	)
	return success == true -- convert to Boolean
end

---@param filePath string
---@return string|nil file content or nil when reading not successful
---@nodiscard
function U.readFile(filePath)
	local file, err = io.open(filePath, "r")
	if not file then return "ERROR: " .. err end
	local content = file:read("*a")
	file:close()
	return content
end

---@return boolean
---@nodiscard
function U.isDarkMode() return hs.execute("defaults read -g AppleInterfaceStyle") == "Dark\n" end

---Repeat a function multiple times, catching timers in table to avoid garbage
---collection. To avoid accumulating too many, only a certain number are kept.
---@param delaySecs number|number[]
---@param callbackFn function
function U.defer(delaySecs, callbackFn)
	local maxTimers = 30
	if type(delaySecs) == "number" then delaySecs = { delaySecs } end
	for _, delay in pairs(delaySecs) do
		U.deferTimerIdx = (U.deferTimerIdx or 0) + 1
		U[U.deferTimerIdx] = hs.timer.doAfter(delay, callbackFn):start()
		if U.deferTimerIdx > maxTimers then U.deferTimerIdx = 0 end
	end
end

---@param mins number
---@return boolean
---@nodiscard
function U.userIdleForMins(mins) return ((hs.host.idleTime() or 0) / 60) > mins end

---@param msg string
function U.notify(msg)
	hs.notify.show("Hammerspoon", "", msg)
	print("💬 " .. msg)
end

---@param title string
---@param msg? string -- if empty, will use title
function U.notifyOnPhone(title, msg)
	if not msg then
		msg = title
		title = "Hammerspoon"
	end

	-- get ntfy.sh id (stored externally, since dotfiles are public)
	local ntfy_id
	local ntfy_id_file = os.getenv("HOME")
		.. "/Library/Mobile Documents/com~apple~CloudDocs/Tech/api-keys/ntfy-sh-id.txt"
	local file = io.open(ntfy_id_file, "r")
	if not file then
		print("❌ [phone-ntfy] Could not find file for ntfy.sh id.")
		return
	end
	ntfy_id = file:read("*l") -- read first line
	file:close()

	-- send
	hs.http.asyncPost(
		"https://ntfy.sh/" .. ntfy_id,
		msg,
		{ Title = title },
		function(httpCode, errmsg)
			local logmsg = httpCode == 200 and title .. ": " .. msg or "❌ phone-ntfy: " .. errmsg
			print("📱 " .. logmsg)
		end
	)
end

---Alerts shown on all screens, and with logging to console
---@param msg string
---@param durationSecs? number
function U.alertAndLog(msg, durationSecs)
	print("🔔 " .. msg)
	local allScreens = hs.screen.allScreens() ---@cast allScreens hs.screen
	for _, screen in pairs(allScreens) do
		hs.alert.show(msg, screen, durationSecs)
	end
end

--------------------------------------------------------------------------------
-- APP UTILS

---get appObject based on literal string (`hs.application(appname)` uses pattern)
---@param appName string literal match
---@return hs.application|nil
---@nodiscard
function U.app(appName) return hs.application.find(appName, true, true) end

---@param appNames string|string[]
function U.openApps(appNames)
	if type(appNames) == "string" then appNames = { appNames } end
	for _, name in pairs(appNames) do
		local invisibleApps = name == "Stats" or name == "BetterTouchTool" -- activating them opens config
		if invisibleApps then
			local running = U.app(name)
			if not running then hs.application.open(name) end
		else
			hs.application.open(name) -- activates if not already open
		end
	end
end

---@param appNames string|string[]
function U.quitApps(appNames)
	if type(appNames) == "string" then appNames = { appNames } end
	for _, name in pairs(appNames) do
		local appObj = U.app(name)
		if appObj then appObj:kill() end
	end
end

---close all tabs instead of closing all windows to avoid confirmation prompt
---"do you really want to x tabs?"
---@param urlPart string|"all"
---@param except1? string
---@param except2? string
---@param except3? string
function U.closeBrowserTabsWith(urlPart, except1, except2, except3)
	local browser = "Brave Browser" -- config
	if not U.app(browser) then return end

	if not except1 then except1 = "__NEVER__" end
	if not except2 then except2 = "__NEVER__" end
	if not except3 then except3 = "__NEVER__" end
	if urlPart == "all" then urlPart = "." end

	local script = ([[
		tell application %q
			repeat with win in (every window)
				set tabsToClose to {}

				repeat with theTab in every tab in win
					if (URL of theTab contains %q) and (URL of theTab does not contain %q) and (URL of theTab does not contain %q) and (URL of theTab does not contain %q) then
						set end of tabsToClose to theTab
					end if
				end repeat

				repeat with theTab in tabsToClose
					close theTab
				end repeat
			end repeat
		end tell
	]]):format(browser, urlPart, except1, except2, except3)
	hs.osascript.applescript(script)

	require("win-management.auto-tile").resetWinCount(browser)
end

function U.closeAllFinderWins()
	U.defer({ 0, 3 }, function()
		local finder = U.app("Finder")
		if not finder then return end
		for _, win in ipairs(finder:allWindows()) do
			win:close()
		end
	end)
	require("win-management.auto-tile").resetWinCount("Finder")
end

function U.quitFullscreenSpaces()
	-- close fullscreen spaces
	local success, err = pcall(function()
		local spacesPerScreen = hs.spaces.allSpaces() --[[@as hs.canvas]]
		if not spacesPerScreen then
			print("⚠️ Could not close fullscreens: No spaces found.")
			return
		end
		for _screen, spaceIdsOfScreen in pairs(spacesPerScreen) do
			local unfocussedSpace = hs.fnutils.find(spaceIdsOfScreen, function(id)
				local isNormalSpace = hs.spaces.spaceType(id) == "user"
				local notFocused = hs.spaces.focusedSpace() ~= id
				return isNormalSpace and notFocused
			end)
			for _, id in ipairs(spaceIdsOfScreen) do
				local isFullScreen = hs.spaces.spaceType(id) ~= "user" -- "fullscreen" or nil
				if isFullScreen then
					if hs.spaces.focusedSpace() == id then -- focussed spaces cannot be closed
						local success, err = hs.spaces.gotoSpace(unfocussedSpace)
						if not success then print("⚠️Could goto next space: " .. err) end
					end
					local success, err = hs.spaces.removeSpace(id)
					print(
						success and "🧹 Closed fullscreen spaces"
							or "❌ Could not close fullscreen: " .. err
					)
				end
			end
		end
	end)
	if not success then print("❌ Exiting fullscreen spaces failed:" .. err, 5) end
end
