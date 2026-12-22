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
		"terraform",
		"hcl",
		"html",
		"htmldjango", -- HTML with {% %} tags (Askama templates)
		"css",
		"sql",
		"yaml",
		"bash",
		"dockerfile",
	},

	lsp = {
		"rust_analyzer",
		"tsc",
		"lua_ls",
		"pyright",
		"terraformls",
		"html",
		"cssls",
		"yamlls",
		"bashls",
		"postgres_lsp", -- needs postgres-language-server.jsonc in the project
	},

	tools = {
		"prettierd",
		"stylua",
		"ruff",
	},

	-- Not formatted on save (<space>= still formats them). The HTML formatter
	-- can break {% %} tags, and the CSS one rewrites whole files. SQL migrations
	-- must not change after they have run.
	no_format_on_save = { "html", "htmldjango", "css", "sql" },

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
		terraform = { "terraform_fmt" }, -- the terraform CLI, see install-linux.sh
		["terraform-vars"] = { "terraform_fmt" },
	},
}
