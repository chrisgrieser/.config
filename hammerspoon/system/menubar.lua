local M = {}

local aw = hs.application.watcher

---CONFIG-----------------------------------------------------------------------
local config = {
	reminderIcon = "✔ ",
	reminderListToOpenOnClick = "Scheduled",
	githubNotifIcon = "● ", -- ⦿◉●○Ⓖ
}

---REMINDER COUNT---------------------------------------------------------------
M.reminderCount = hs.menubar.new(false, "reminderCount") --[[@as hs.menubar]]

local function updateReminderCount()
	if #hs.screen.allScreens() == 2 then
		M.reminderCount:removeFromMenuBar()
		return
	end
	if M.updateReminders and M.updateReminders:isRunning() then
		M.updateReminders:terminate()
		M.updateReminders = nil
	end

	M.updateReminders = hs.task
		.new("./system/menubar/count-reminders.sh", function(code, stdout, stderr)
			if code ~= 0 then
				U.notify("❌ Could not update reminders count: " .. stderr)
				return
			end
			local count = tonumber(stdout) or "?"
			if count == 0 then
				M.reminderCount:removeFromMenuBar()
			else
				M
					.reminderCount
					:returnToMenuBar()
					:setTitle(config.reminderIcon .. count) ---@diagnostic disable-line: undefined-field
					:setClickCallback(function()
						hs.application.open("Reminders")
						-- open list in Reminders
						hs.osascript.applescript(([[
							tell application "System Events" to tell process "Reminders"
								click menu item %q of menu of menu item "Go To" of menu "View" of menu bar 1
							end tell
						]]):format(config.reminderListToOpenOnClick))
					end)
			end
		end)
		:start()
end

--------------------------------------------------------------------------------

M.githubNotifCount = hs.menubar.new(false, "githubNotifCount") --[[@as hs.menubar]]

local function updateGithubNotifCount()
	if #hs.screen.allScreens() == 2 then
		M.githubNotifCount:removeFromMenuBar()
		return
	end
	if M.updateGithubNotifCount and M.updateGithubNotifCount:isRunning() then
		M.updateGithubNotifCount:terminate()
		M.updateGithubNotifCount = nil
	end

	-- running `curl` request in a shell script, since hammerspoons's
	-- `hs.http` seems to be buggy and automatically caches request results with
	-- no way of updating them?
	M.updateGithubNotifCount = hs.task
		.new("./system/menubar/github-notif-count.sh", function(code, stdout, stderr)
			local msg = stderr ~= "" and stderr or stdout
			if code ~= 0 then print("❌ [Menubar: GitHub notifications] " .. msg) end
			local count = tonumber(stdout) or "?" -- script returns non-number on error
			if count == 0 then
				M.githubNotifCount:removeFromMenuBar()
			else
				M
					.githubNotifCount
					:returnToMenuBar()
					:setTitle(config.githubNotifIcon .. count) ---@diagnostic disable-line: undefined-field
					:setClickCallback(
						function() hs.urlevent.openURL("https://github.com/notifications") end
					)
			end
		end)
		:start()
end

---TRIGGERS---------------------------------------------------------------------

-- 0. initialize
if U.isSystemStart() then
	U.defer({ 3, 10 }, updateReminderCount) -- wait for sync
else
	updateReminderCount()
end
updateGithubNotifCount()

-- 1. timer
M.timer = hs.timer
	.doEvery(120, function()
		updateReminderCount()
		updateGithubNotifCount()
	end)
	:start()

-- 2. app watcher
M.appWatcher = aw.new(function(appName, event, _appObj)
	if event == aw.terminated or event == aw.deactivated then
		if appName == "Reminders" or appName == "Calendar" then updateReminderCount() end
		if appName == "Brave Browser" then updateGithubNotifCount() end
	end
end):start()

-- 3. URI (used by Alfred workflows)
hs.urlevent.bind("menubar-reminders-update", updateReminderCount)
hs.urlevent.bind("menubar-github-notifications-update", updateGithubNotifCount)

-- 4. screen count change
M.displayCountWatcher = hs.screen.watcher
	.new(function()
		updateReminderCount()
		updateGithubNotifCount()
	end)
	:start()

-- 5. wake
M.wakeWatcher = hs.caffeinate.watcher
	.new(function()
		if hs.caffeinate.watcher.systemDidWake then
			updateReminderCount()
			updateGithubNotifCount()
		end
	end)
	:start()

--------------------------------------------------------------------------------
return M
