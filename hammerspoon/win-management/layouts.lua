local M = {} -- persist from garbage collector

local display = require("appearance.darkmode-and-brightness")
local env = require("meta.environment")
local wu = require("win-management.window-utils")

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

---LAYOUTS---------------------------------------------------------------------

---@param shouldDarkenDisplay? boolean
local function workLayout(shouldDarkenDisplay)
	if M.isLayouting then return end
	M.isLayouting = true
	U.defer(1, function() M.isLayouting = false end)

	print("🔲 Layout: work")
	dockSwitcher("work")

	-- exit potential fullscreen
	local curWin = hs.window.frontmostWindow()
	if curWin and curWin:isFullScreen() then curWin:setFullScreen(false) end

	-- screen
	display.autoSwitch()
	if shouldDarkenDisplay then
		display.darkenImacDisplay()
	else
		U.defer(1, function() display.autoSetBrightness() end) -- await auto-switch
	end

	-- close things
	U.closeAllFinderWins()
	U.defer({ 0, 5 }, function() U.closeBrowserTabsWith("all", "mail.google.com") end)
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
		U.openApps("Stats")
	end)
end

local function movieLayout()
	if env.isAtOffice then return end
	if M.isLayouting then return end
	M.isLayouting = true
	U.defer(2.5, function() M.isLayouting = false end)

	print("🔲 Layout: movie")
	dockSwitcher("movie")

	-- turn off showing hidden files
	hs.execute("defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder")

	-- screen
	display.setDarkMode("dark")
	U.defer({ 1, 3 }, display.darkenImacDisplay)

	-- move mouse to center of projector
	local projector = hs.screen.find("SGD SX8")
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
	U.closeBrowserTabsWith("all", "youtube", "netflix", "crunchyroll")
	U.quitApps("IINA")
	U.closeAllFinderWins()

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

-- 1. URI (for Touchpad via BetterTouchTool)
hs.urlevent.bind("movie-layout", movieLayout)

-- 2. Systemstart 
if U.isSystemStart() then workLayout() end

-- 3. Display count change: auto-set layout
local screenWatcher = hs.screen.watcher.new
M.displayCountWatcher = screenWatcher(function()
	-- guard count Dock changes also trigger this screenwatcher
	local currentScreenCount = #hs.screen.allScreens()
	if M.prevScreenCount == currentScreenCount then return end
	M.prevScreenCount = currentScreenCount

	if env.hasProjector() then
		movieLayout()
	else
		-- when turning projector off at night, then the display should be dark so
		-- not to get up to just turn down brightness
		local shouldDarkenDisplay = U.betweenTime(22, 6)
		workLayout(shouldDarkenDisplay)
	end
end):start()

-- 4. Hotkeys (DEPRECATION check if still needed later)
hs.hotkey.bind({}, "home", workLayout)
hs.hotkey.bind({}, "end", movieLayout)

--------------------------------------------------------------------------------
return M
