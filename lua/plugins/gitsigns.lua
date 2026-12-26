-- Git changes as thin bars beside the line numbers: added, changed, removed.
-- ]h and [h jump to the next and previous change. The statusline reads its added/changed/removed counts from here too.
return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPost", "BufNewFile" },
	keys = {
		{ "]h", function() require("gitsigns").nav_hunk("next") end, desc = "Next change" },
		{ "[h", function() require("gitsigns").nav_hunk("prev") end, desc = "Previous change" },
	},
	opts = {
		signs = {
			add = { text = "▎" },
			change = { text = "▎" },
			delete = { text = "\u{f0da}" },
			topdelete = { text = "\u{f0da}" },
			changedelete = { text = "▎" },
			untracked = { text = "▎" },
		},
		signs_staged = {
			add = { text = "▎" },
			change = { text = "▎" },
			delete = { text = "\u{f0da}" },
			topdelete = { text = "\u{f0da}" },
			changedelete = { text = "▎" },
		},
	},
}
