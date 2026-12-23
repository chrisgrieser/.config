local M = {} -- persist from garbage collector

local display = require("appearance.darkmode-and-brightness")
local env = require("meta.environment")
local music = require("apps.music")
local wu = require("win-management.window-utils")
local doEvery = hs.timer.doEvery

---HELPERS----------------------------------------------------------------------

---@param dockToUse string
local function dockSwitcher(dockToUse)
	if env.isAtMother then dockToUse = "mother-" .. dockToUse end
	local alfredUri = "alfred://runtrigger/de.chris-grieser.dock-switcher/load-dock-layout/?argument="
		.. dockToUse
	U.openUrlInBg(alfredUri)
end

local function isWorkWeek()
	local weekday = tostring(os.date("%a"))
	return weekday ~= "Sat" and weekday ~= "Sun"
end

---@param status boolean
local function connectProjector(status)
	if not (env.isAtHome or env.isAtMother) then return end
	if env.hasProjector() == status then return end

	local setTo = status and "on" or "off"
	if not U.app("BetterDisplay") then
		local app = hs.application.open("BetterDisplay")
		if not app then
			U.alertAndLog("Could not find BetterDisplay.")
			return
		end
	end

	-----------------------------------------------------------------------------
	hs.caffeinate.declareUserActivity() -- ensure mac is awake for `BetterDisplay`

	U.defer({ 1, 3 }, function()
		-- DOCS https://github.com/waydabber/BetterDisplay/wiki/Integration-features,-CLI#cli-access-by-installing-betterdisplaycli
		-- https://github.com/waydabber/BetterDisplay/wiki/Integration-features,-CLI#syntax-for-custom-url-scheme-integration
		local uri = ("BetterDisplay://set?name=%s&connected=%s"):format(env.projectorName, setTo)
		U.openUrlInBg(uri)
	end)

	U.defer(4, require("appearance.hole-cover").update)
end

---LAYOUTS---------------------------------------------------------------------

---@param setDisplay? "dark"
local function workLayout(setDisplay)
	if M.isLayouting then return end
	M.isLayouting = true
	U.defer(1, function() M.isLayouting = false end)

	print("🔲 Layout: work")
	M.currentLayout = "work"
	dockSwitcher("work")

	-- exit potential fullscreen
	local curWin = hs.window.frontmostWindow()
	if curWin:isFullScreen() then curWin:setFullScreen(false) end

	-- screen
	connectProjector(false)
	display.autoSwitch()
	if setDisplay == "dark" then
		display.darkenImacDisplay()
	else
		U.defer(1, function() display.autoSetBrightness() end) -- await auto-switch
	end

	-- close things
	U.closeAllFinderWins()
	U.closeBrowserTabsWith("all", "mail.google.com") -- exception to not close Gmail PWA
	U.quitVideoApps()

	-- open things
	U.openApps {
		"Ivory",
		isWorkWeek() and "Slack" or nil,
		"Gmail", -- last to activate it
	}
	U.defer(2, function()
		local gmail, ivory, slack = U.app("Gmail"), U.app("Ivory"), U.app("Slack")
		if ivory then wu.moveResize(ivory:mainWindow(), wu.toTheSide) end
		if slack then wu.moveResize(slack:mainWindow(), wu.pseudoMax) end
		if gmail then wu.moveResize(gmail:mainWindow(), wu.pseudoMax) end
		U.openApps { "Stats", "AlfredExtraPane" }
	end)
end

local function movieLayout()
	if env.isAtOffice then return end
	if M.isLayouting then return end
	M.isLayouting = true
	U.defer(2.5, function() M.isLayouting = false end)

	print("🔲 Layout: movie")
	M.currentLayout = "movie"
	dockSwitcher("movie")
	music.music_trigger("stop-music-and-lights-off", "no-notification")

	-- turn off showing hidden files
	hs.execute("defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder")

	-- screen
	connectProjector(true)
	display.setDarkMode("dark")
	U.defer({ 1, 3 }, display.darkenImacDisplay)

	-- move mouse to center of projector
	local projector = hs.screen.find(env.projectorName)
	if projector then
		local frame = projector:fullFrame()
		if frame.w and frame.h then
			local centerPos = { x = frame.w / 2, y = frame.h / 2 }
			hs.mouse.setRelativePosition(centerPos, projector)
		end
	end

	-- move potential browser windows to projector
	local browserName = "Brave Browser"
	local browser = U.app(browserName)
	if browser then
		for _, win in pairs(browser:allWindows()) do
			win:moveToScreen(projector)
		end
	end

	-- for when resetting movie layout
	if M.currentLayout == "movie" then
		U.closeBrowserTabsWith("all", "youtube", "netflix", "crunchyroll")
		U.quitApps("IINA")
		U.closeAllFinderWins()
	end

	-- open / quit apps
	U.openApps("YouTube")
	if env.isAtHome then U.openApps("BetterTouchTool") end
	U.defer({ 1, 3 }, function() -- defer so external display is detected
		local youtube = U.app("YouTube")
		if not youtube then return end
		youtube:activate()

		local youtubeWin = youtube:mainWindow()
		if not youtubeWin or not projector then return end
		if youtubeWin:screen():id() ~= projector:id() then youtubeWin:moveToScreen(projector) end
	end)

	U.quitApps {
		"Stats",
		"Signal",
		"Slack",
		"Alfred Preferences",
		"Highlights",
		"Obsidian",
		"Gmail",
		"Ivory",
		"Reminders",
		"Calendar",
	}
end

---WHEN TO SET LAYOUT-----------------------------------------------------------

-- 1. Hotkeys
hs.hotkey.bind({}, "home", workLayout)
hs.hotkey.bind({}, "end", movieLayout)

-- 2. URI (for Touchpad via BetterTouchTool or Voice via Siri)
hs.urlevent.bind("movie-layout", function()
	U.sound("Bottle") -- indicate that Touchpad/Voice was triggered
	movieLayout()
end)

-- 3. Systemstart
if U.isSystemStart() then workLayout() end

--------------------------------------------------------------------------------

local config = {
	checkIntervalMins = 10,
	timeToReactSecs = 20,
	sleeptimerAfterMins = 60,
	longIdleAfterMins = 120,
}

-- 4. Long idle
M.longIdleTimer = doEvery(config.checkIntervalMins * 60, function()
	local userIsLongIdle = U.userIdleForMins(config.longIdleAfterMins)
	if userIsLongIdle and M.currentLayout == "movie" then
		print("⌛ Long idle")
		workLayout("dark")
		U.defer(10, hs.caffeinate.lockScreen)
	end
end):start()

-- 5. Sleep timer
-- When video app is running, check every x min if device has been idle for y
-- mins and reset to work layout.
M.sleepTimer = doEvery(config.checkIntervalMins * 60, function()
	local userIsActive = function() return not U.userIdleForMins(config.sleeptimerAfterMins) end
	local noVideoAppRunning = not (hs.fnutils.some(U.videoAndAudioApps, U.app))
	if userIsActive() or noVideoAppRunning then return end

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
		workLayout("dark")
	end)
end):start()

--------------------------------------------------------------------------------
return M
