-- Animated cursor trail: no particles, the default 17 ms frames, and a short
-- quick trail.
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

		-- Shorter, quicker trail (the plugin's "faster smear" recipe)
		stiffness = 0.8,
		trailing_stiffness = 0.6,
		damping = 0.95,
		distance_stop_animating = 0.5,
	},
}
