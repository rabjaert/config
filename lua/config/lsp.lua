-- LSP behaviour. Servers are installed and enabled by mason-lspconfig
-- (see lua/plugins/mason-lspconfig.lua); this file only sets how they act.
-- Completion is handled by blink.cmp, formatting by conform.nvim.

-- Tell every server what blink.cmp's completion supports (snippets etc.)
vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities({
		workspace = {
			didChangeWatchedFiles = { dynamicRegistration = true },
		},
	}),
})

-- rust-analyzer watches files itself when the client doesn't. Neovim's watcher
-- (inotifywait) also covers target/, and shows an error for every temporary
-- folder cargo deletes while building.
vim.lsp.config("rust_analyzer", {
	capabilities = {
		workspace = {
			didChangeWatchedFiles = { dynamicRegistration = false },
		},
	},
	settings = {
		["rust-analyzer"] = {
			-- Analyse crates when needed instead of all of them at startup
			cachePriming = { enable = false },
			-- On save, only check the crate you're in, not the whole workspace
			check = { workspace = false },
		},
	},
})

-- Neovim calls HTML files with {% %} tags "htmldjango"; the server only knows "html".
vim.lsp.config("html", {
	filetypes = { "html", "htmldjango" },
	get_language_id = function()
		return "html"
	end,
})

vim.diagnostic.config({
	-- A dot and the number of problems on every line but the cursor's, where
	-- lua/plugins/inline-diagnostic.lua shows the messages
	virtual_text = {
		current_line = false,
		spacing = 2,
		prefix = function(_, i, total)
			return i == total and ("● " .. total) or ""
		end,
		format = function()
			return ""
		end,
	},
	-- no icons, only the line number in the colour of the worst problem
	signs = {
		text = { "", "", "", "" },
		numhl = { "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo", "DiagnosticHint" },
	},
	underline = true,
	severity_sort = true,
})

-- Show inferred types and parameter names inline (<space>lh toggles)
vim.lsp.inlay_hint.enable(true)

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(args)
		-- Built-in defaults already give: K hover, grn rename, gra code action,
		-- grr references, gri implementation, [d / ]d diagnostics.
		-- Everything else LSP lives under <space>l.
		local function bmap(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = args.buf, silent = true, desc = "LSP: " .. desc })
		end
		local fzf = function(name)
			return function()
				require("fzf-lua")[name]()
			end
		end

		bmap("gd", vim.lsp.buf.definition, "Go to definition")
		bmap("gD", vim.lsp.buf.declaration, "Go to declaration")

		bmap("<leader>lr", vim.lsp.buf.rename, "Rename symbol")
		bmap("<leader>la", vim.lsp.buf.code_action, "Code action")
		bmap("<leader>lf", function()
			require("conform").format({ async = true, lsp_format = "fallback" })
		end, "Format buffer")
		bmap("<leader>ld", vim.diagnostic.open_float, "Show diagnostic")
		bmap("<leader>lq", function()
			vim.diagnostic.setqflist({ open = true })
		end, "All diagnostics")
		bmap("<leader>ls", fzf("lsp_document_symbols"), "Symbols in file")
		bmap("<leader>lS", fzf("lsp_live_workspace_symbols"), "Symbols in project")
		bmap("<leader>lR", fzf("lsp_references"), "References (fuzzy)")
		bmap("<leader>lh", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
		end, "Toggle inlay hints")
	end,
})
