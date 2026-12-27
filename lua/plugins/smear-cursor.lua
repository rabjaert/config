-- Animated cursor: the head snaps to its target, a wedge-shaped tail follows.
-- No particles, and the default 17 ms frames.
--
-- If you turn particles back on, raise max_kept_windows (default 50) above the
-- most windows one animation needs. Windows beyond it are closed and recreated
-- on every frame, and Neovim never frees the highlight namespace of a closed
-- one, so redraws get slower the longer the editor stays open.
return {
	"sphamba/smear-cursor.nvim",
	event = "VeryLazy",
	opts = {
		smear_insert_mode = false, -- no animation while typing

		stiffness = 0.8, -- fast head
		trailing_stiffness = 0.3, -- slower tail; lower gives a longer trail
		damping = 0.9, -- lower is bouncier
		distance_stop_animating = 0.3,
		transparent_bg_fallback_color = require("theme").palette.bg, -- the editor is see-through

		-- Smooth diagonal edges on the trail. Needs a terminal that draws the
		-- "Symbols for Legacy Computing" block (Ghostty does); set to false if
		-- the trail shows up as boxes or question marks.
		legacy_computing_symbols_support = true,
	},
}
