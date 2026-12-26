-- Lights up the indent line of the block the cursor is in.
return {
	"nvim-mini/mini.indentscope",
	event = { "BufReadPost", "BufNewFile" },
	init = function()
		-- not in file lists, the home screen, help and other tool windows
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "oil", "dashboard", "help", "lazy", "mason", "fzf", "compilation", "undotree", "NeogitStatus" },
			callback = function(args)
				vim.b[args.buf].miniindentscope_disable = true
			end,
		})
	end,
	config = function()
		local scope = require("mini.indentscope")
		scope.setup({
			symbol = "│",
			options = { try_as_border = true },
			draw = { delay = 0, animation = scope.gen_animation.none() },
		})
	end,
}
