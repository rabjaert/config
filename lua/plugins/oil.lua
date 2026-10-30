return {
	"stevearc/oil.nvim",
	lazy = false, -- needed to take over `nvim .`
	keys = {
		{ "<leader>-", "<cmd>Oil<cr>", desc = "Open parent directory" },
		{ "<leader>d", "<cmd>Oil<cr>", desc = "Dired" },
	},
	opts = {
		default_file_explorer = true,
		watch_for_changes = true,
		columns = { "permissions", "size", "mtime" }, -- dired -alh feel
		view_options = { show_hidden = true },
		-- Keep Ctrl-h/l for moving between windows (Oil uses them for a
		-- horizontal split and refresh).
		keymaps = {
			["<C-h>"] = false,
			["<C-l>"] = false,
		},
	},
}
