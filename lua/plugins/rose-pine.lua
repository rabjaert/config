-- The colour theme. See-through, so Ghostty's background picture shows.
return {
	"rose-pine/neovim",
	name = "rose-pine",
	lazy = false,
	priority = 1000, -- before the other plugins, so nothing flashes unstyled
	config = function()
		require("rose-pine").setup({
			variant = "main",
			styles = { transparency = true, italic = false },
			-- lighter than the original, to stay readable on the picture
			palette = { main = { pine = "#4f9fbd", muted = "#8f8aa8", subtle = "#a5a1bd" } },
			highlight_groups = {
				-- italics only on comments and keywords
				Comment = { italic = true },
				Keyword = { italic = true },
				["@keyword.import"] = { italic = true },
				["@keyword.return"] = { italic = true },
				["@keyword.repeat"] = { italic = true },
				["@keyword.conditional"] = { italic = true },
				ColorColumn = { bg = "NONE" },
				LspInlayHint = { fg = "muted", inherit = false },
				-- cursor colour per mode, used by guicursor in lua/config/ui.lua
				nCursor = { fg = "base", bg = "rose" },
				iCursor = { fg = "base", bg = "foam" },
				vCursor = { fg = "base", bg = "iris" },
				rCursor = { fg = "base", bg = "love" },
			},
		})
		vim.cmd.colorscheme("rose-pine-main")
	end,
}
