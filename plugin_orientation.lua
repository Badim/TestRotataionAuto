-- Canonical Simulator stub for the Android-only orientation plugin.
-- Other compatibility shims should forward to this module.

local lib = {}

function lib.set(mode)
	-- Keep Simulator runs alive even though the Android binary is not loaded there.
	print("[plugin.orientation] Simulator stub set(" .. tostring(mode) .. ")")
end

return lib
