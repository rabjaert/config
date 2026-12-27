-- The command line (: and /) in a rounded box in the middle of the screen, and
-- messages as short lines in the bottom corner. :Noice shows the history.
return {
	"folke/noice.nvim",
	event = "VeryLazy",
	dependencies = { "MunifTanjim/nui.nvim" },
	opts = {
		messages = { view = "mini", view_error = "mini", view_warn = "mini" },
		notify = { view = "mini" },
		lsp = {
			progress = { enabled = false }, -- the statusline has a spinner
			signature = { enabled = false }, -- blink.cmp shows it
			hover = { enabled = false },
			message = { enabled = false },
		},
		presets = { long_message_to_split = true },
	},
}
