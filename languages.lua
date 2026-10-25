return {
	treesitter = {
		"c",
		"lua",
		"rust",
		"typescript",
		"tsx",
		"javascript",
		"json",
		"toml",
		"markdown",
		"python",
	},

	lsp = {
		"rust_analyzer",
		"tsc",
		"lua_ls",
		"pyright",
	},

	tools = {
		"prettierd",
		"stylua",
		"ruff",
	},

	formatters = {
		lua = { "stylua" },
		rust = { "rustfmt" }, -- comes with rustup, not Mason
		typescript = { "prettierd" },
		typescriptreact = { "prettierd" },
		javascript = { "prettierd" },
		javascriptreact = { "prettierd" },
		json = { "prettierd" },
		markdown = { "prettierd" },
		python = { "ruff_format", "ruff_format_imports" },
	},
}
