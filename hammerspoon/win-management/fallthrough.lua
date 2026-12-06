local M = {}

local wf = hs.window.filter
local aw = hs.application.watcher
--------------------------------------------------------------------------------

local conf = {
	fallthrough = {
		whenAppWinless = { "Finder", "Brave Browser", "Obsidian", "Hammerspoon" },
		always = { "Ivory", "Transmission" },
	},
}

--------------------------------------------------------------------------------

local function fallthrough()
	local frontApp = hs.application.frontmostApplication()
	local name = frontApp:name()
	local noWin = #(frontApp:allWindows()) == 0
	local fallthroughWhenNoWin = hs.fnutils.contains(conf.fallthrough.whenAppWinless, name)
	local fallThroughAlways = hs.fnutils.contains(conf.fallthrough.always, name)
	if not (noWin and fallthroughWhenNoWin) and not fallThroughAlways then return end

	local allVisibleWins = hs.window:orderedWindows() -- all visible windows in order
	local neovide = U.app("Neovide") -- FIX neovide win not being detected properly
	if neovide and neovide:mainWindow() then table.insert(allVisibleWins, neovide:mainWindow()) end

	for _, win in ipairs(allVisibleWins) do
		local app = win:application()
		if not app then goto continue end
		local appWinToIgnore = hs.fnutils.contains(conf.fallthrough.always, app:name())
		if not appWinToIgnore and win:isStandard() then
			win:focus()
			return
		end
		::continue::
	end
end

---TRIGGERS---------------------------------------------------------------------

-- BUG windowDestroyed does not trigger since macOS Golden Gate
M.wf_windowDestroyed = wf
	.new(true) -- `true` = any app
	:setOverrideFilter({ allowRoles = "AXStandardWindow", rejectTitles = { "^Login$", "^$" } })
	:subscribe(wf.windowDestroyed, fallthrough)

-- HACK workaround, latch onto `cmd+w` for window destruction via Karabiner
hs.urlevent.bind("cmd-w-on-fallthrough-when-app-winless", function()
	fallthrough() -- no delay needed, since URI have minor delay already
end)

M.aw_winlessAppActivated = aw.new(function(name, ev, _app)
	if ev == aw.activated and hs.fnutils.contains(conf.fallthrough.whenAppWinless, name) then
		U.defer(0.2, fallthrough) -- wait for window creation/switch
	end
end):start()

--------------------------------------------------------------------------------
return M
