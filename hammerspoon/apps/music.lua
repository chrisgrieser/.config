local M = {} -- persist from garbage collector

local env = require("meta.environment")
local aw = hs.application.watcher
--------------------------------------------------------------------------------

---@param action "music-pause"|"music-play"|"stop-music-and-lights-off"
---@param noNotification? "no-notification"
M.music_trigger = function(action, noNotification)
	local alexaTrigger = os.getenv("HOME")
		.. "/Library/Mobile Documents/com~apple~CloudDocs/Tech/alexa/virtual-trigger"
	if not U.isExecutableFile(alexaTrigger) then return end
	print("🎵 Music: " .. action)

	if M.music_task and M.music_task:isRunning() then M.music_task:terminate() end
	local args = { action, "silent" }
	if noNotification then args[2] = "no-notification" end
	M.music_task = hs.task.new(alexaTrigger, nil, args):start()
end

-- auto-pause/resume music on launch/quit of apps with sound or on Steam games
M.aw_music = aw.new(function(appName, event, app)
	if env.hasProjector() or not env.isAtHome then return end
	if not (event == aw.launched or event == aw.terminated) then return end

	local audioApp = hs.fnutils.contains(U.videoAndAudioApps, appName)
	local steamGames = (app:path() or ""):find("/Application Support/Steam/steamapps/common/")
	local otherGames = (app:path() or ""):find("/Applications/StarCraft II/")
	if not (audioApp or steamGames or otherGames) then return end

	local action = event == aw.launched and "pause" or "play"

	-- don't restart playing if there is still another audio app running
	for _, name in pairs(U.videoAndAudioApps) do
		local otherAudioAppRunning = name ~= appName and U.app(name)
		if otherAudioAppRunning then return end
	end

	M.music_trigger("music-" .. action)
end)

M.aw_music:start()

--------------------------------------------------------------------------------
return M
