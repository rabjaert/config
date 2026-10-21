return {
	"sphamba/smear-cursor.nvim",
	opts = {
		cursor_color = "#fabd2f",
		time_interval = 7,
		stiffness = 0.5, -- slower head, more visible movement
		trailing_stiffness = 0.25, -- long trail
		trailing_exponent = 3,
		damping = 0.8, -- a tiny bit of springiness
		distance_stop_animating = 0.2,
		never_draw_over_target = true,
		hide_target_hack = true,
		smear_insert_mode = false,

		particles_enabled = true,
		particles_per_second = 200,
		particles_per_length = 15,
		particle_max_lifetime = 400,
		particle_max_initial_velocity = 12,
		particle_spread = 0.6,
		particle_damping = 0.2,
		particle_gravity = -20, -- sparks drift slightly upward
		min_distance_emit_particles = 2,
	},
}
