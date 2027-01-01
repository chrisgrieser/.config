local M = {}
--------------------------------------------------------------------------------

local device = hs.host.localizedName()
M.isAtOffice = (device:find("[Mm]ini") or device:find("eduroam") or device:find("Office")) ~= nil
M.isAtMother = device:find("Mother") ~= nil

M.isAtHome = (device:find("iMac") and device:find("Home")) ~= nil
M.projectorName = "SGD SX8" -- get via: hs.screen.allScreens()[1]:name()

---not static variable, since projector connection can change during runtime
---@nodiscard
---@return boolean
function M.hasProjector()
	if M.isAtOffice then return false end
	return #hs.screen.allScreens() > 1
end

--------------------------------------------------------------------------------
return M
