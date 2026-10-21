return {
	"sphamba/smear-cursor.nvim",
	opts = {
		cursor_color = "#fe8019", -- gruvbox orange while moving
		stiffness = 0.75,
		trailing_stiffness = 0.45, -- slightly longer trail than before
		damping = 0.9,
		distance_stop_animating = 0.5,
		never_draw_over_target = true,
		hide_target_hack = true,
		smear_insert_mode = false,

		-- light particles
		particles_enabled = true,
		particles_per_second = 80,
		particles_per_length = 6,
		particle_max_lifetime = 250, -- sparks fade fast
		particle_max_initial_velocity = 8,
		particle_spread = 0.4,
		particle_damping = 0.3,
		particle_gravity = 0,
		min_distance_emit_particles = 3, -- no sparks on tiny moves like l/h
	},
}
