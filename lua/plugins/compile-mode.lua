-- Emacs M-x compile: run a command, jump through errors, recompile.
return {
	"ej-shafran/compile-mode.nvim",
	branch = "latest",
	dependencies = { "nvim-lua/plenary.nvim" },
	cmd = { "Compile", "Recompile", "NextError", "PrevError" },
	keys = {
		{ "<leader>c", ":Compile ", desc = "Compile" },
		{ "<leader>r", "<cmd>Recompile<cr>", desc = "Recompile" },
		{ "]e", "<cmd>NextError<cr>", desc = "Next error" },
		{ "[e", "<cmd>PrevError<cr>", desc = "Previous error" },
	},
	init = function()
		vim.g.compile_mode = {
			default_command = "make -k ",
			bang_expansion = true, -- allow `:Compile cc %`
			recompile_no_fail = true,
			ask_about_save = false,
			error_regexp_table = {
				-- Rust/cargo:  "  --> src/main.rs:17:5"  (relative or absolute path)
				cargo_arrow = {
					regex = "^\\s*--> \\(.\\+\\):\\([1-9][0-9]*\\):\\([1-9][0-9]*\\)$",
					filename = 1,
					row = 2,
					col = 3,
					priority = 2,
				},
				-- TypeScript (tsc --pretty false):  "src/app.ts(13,23): error TS2322: ..."
				typescript = {
					regex = "^\\(.\\+\\)(\\([1-9][0-9]*\\),\\([1-9][0-9]*\\)): error TS[1-9][0-9]*:",
					filename = 1,
					row = 2,
					col = 3,
					priority = 2,
				},
			},
		}
	end,
}
