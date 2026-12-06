local reloadIndicator = "/tmp/hs-is-reloading"

-- URI for Justfile
hs.urlevent.bind("hs-reload", function()
	hs.execute("touch " .. reloadIndicator) -- detect whether start or reload via U.isSystemStart()
	local timestamp = tostring(os.time())
	U.writeToFile(reloadIndicator, timestamp, false)
	U.defer(0.1, hs.reload)
end)

if U.isSystemStart() then
	hs.notify.show("Hammerspoon", "", "✅ Finished loading")
else
	print("\n----------------------- HAMMERSPOON RELOAD --------------------------\n")

	local timestamp = assert(tonumber(U.readFile(reloadIndicator)), "Could not read timestamp")
	local diff = os.difftime(os.time(), timestamp)
	local msg = ("✅ Reloaded Hammerspoon in %ds"):format(diff)
	hs.alert("\n  " .. msg .. "  \n")
	os.remove(reloadIndicator)

	U.defer(0.2, require("appearance.console").cleanupConsole)
end
