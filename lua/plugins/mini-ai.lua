-- More text objects, for use after d, c, y, v:
--   af / if   a whole function / its body        daf  delete the function
--   aa / ia   an argument with / without comma   cia  change the argument
--   ac / ic   a class, impl or struct            vic  select its body
--   au / iu   a function call / its arguments    ciu  change the arguments
-- Functions and classes are found with tree-sitter; the queries come from
-- nvim-treesitter-textobjects.
return {
	"nvim-mini/mini.ai",
	event = "VeryLazy",
	dependencies = { { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" } },
	config = function()
		local ai = require("mini.ai")
		ai.setup({
			n_lines = 500,
			custom_textobjects = {
				f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
				c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
				u = ai.gen_spec.function_call(),
			},
		})
	end,
}
