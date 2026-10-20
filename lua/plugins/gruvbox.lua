-- Gruvbox, hard contrast on a pure black background with yellow keywords.
-- Active when vim.g.theme = "gruvbox" (set in lua/config/options.lua).
return {
	"ellisonleao/gruvbox.nvim",
	lazy = false,
	priority = 900,
	config = function()
		local p = require("gruvbox").palette
		require("gruvbox").setup({
			contrast = "hard",
			italic = { strings = false, emphasis = false, comments = false, operators = false, folds = false },
			palette_overrides = {
				dark0_hard = "#000000", -- pure black background
			},
			overrides = {
				-- Yellow keywords and types, cream text, like the screenshot
				Keyword = { fg = p.bright_yellow },
				Statement = { fg = p.bright_yellow },
				Conditional = { fg = p.bright_orange },
				Repeat = { fg = p.bright_orange },
				["@keyword"] = { fg = p.bright_yellow },
				["@keyword.function"] = { fg = p.bright_yellow },
				["@keyword.return"] = { fg = p.bright_yellow },
				["@keyword.conditional"] = { fg = p.bright_orange },
				Type = { fg = p.light1 },
				["@type"] = { fg = p.light1 },
				String = { fg = p.neutral_yellow },
				["@string"] = { fg = p.neutral_yellow },
				SignColumn = { bg = "#000000" },
				NormalFloat = { bg = "#0d0d0d" },
			},
		})
		if vim.g.theme == "gruvbox" then
			vim.o.background = "dark"
			vim.cmd.colorscheme("gruvbox")
		end
	end,
}
