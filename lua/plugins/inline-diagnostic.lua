-- The problem on the cursor's line as a rounded bubble, wrapped when it is
-- long. Other lines show a dot and a count (lua/config/lsp.lua); ]d and [d
-- jump between them.
return {
	"rachartier/tiny-inline-diagnostic.nvim",
	event = "LspAttach",
	config = function()
		-- At most three messages, or a line with many problems covers the code
		-- below it. The plugin has no option for this.
		local filter = require("tiny-inline-diagnostic.filter")
		local under_cursor = filter.under_cursor
		filter.under_cursor = function(...)
			return vim.list_slice(under_cursor(...), 1, 3)
		end

		require("tiny-inline-diagnostic").setup({
			preset = "modern",
			-- the editor is see-through, so mix the bubble with the theme's background
			hi = { mixing_color = require("theme").palette.bg },
			options = {
				add_messages = { show_multiple_glyphs = false }, -- one dot per message
			},
		})
	end,
}
