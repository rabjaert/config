local aug = vim.api.nvim_create_augroup("config", { clear = true })

-- Strip trailing whitespace on save
vim.api.nvim_create_autocmd("BufWritePre", {
	group = aug,
	callback = function()
		local view = vim.fn.winsaveview()
		vim.cmd([[keeppatterns %s/\s\+$//e]])
		vim.fn.winrestview(view)
	end,
})

-- Makefiles need real tabs
vim.api.nvim_create_autocmd("FileType", {
	group = aug,
	pattern = "make",
	callback = function()
		vim.bo.expandtab = false
	end,
})

-- Simple-c-mode feel: 4-space C with plain cinoptions
vim.api.nvim_create_autocmd("FileType", {
	group = aug,
	pattern = { "c", "cpp" },
	callback = function()
		vim.bo.shiftwidth = 4
		vim.bo.cindent = true
		vim.bo.cinoptions = "l1,:0,g0,(0"
	end,
})

-- No indent guides in prose (they draw lines through ASCII diagrams)
vim.api.nvim_create_autocmd("FileType", {
	group = aug,
	pattern = { "markdown", "text" },
	callback = function()
		vim.opt_local.listchars:remove("leadmultispace")
	end,
})

-- Auto project root: when you open a file, cd to its project root (the nearest
-- folder with one of these markers). Keeps compile mode's relative error paths,
-- fzf-lua searches and LSP all pointing at the same project.
local root_markers = { "Cargo.toml", "package.json", "tsconfig.json", "go.mod", "Makefile", ".git" }
vim.api.nvim_create_autocmd("BufEnter", {
	group = aug,
	callback = function(args)
		if vim.bo[args.buf].buftype ~= "" then
			return
		end -- skip terminals, oil, compilation etc.
		local root = vim.fs.root(args.buf, root_markers)
		if root and root ~= vim.fn.getcwd() then
			vim.fn.chdir(root)
		end
	end,
})

-- Tree-sitter highlighting and indent wherever a parser exists
vim.api.nvim_create_autocmd("FileType", {
	group = aug,
	callback = function(args)
		if pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

vim.o.autoread = true
vim.o.updatetime = 250

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	callback = function()
		if vim.fn.mode() ~= "c" then
			vim.cmd("checktime")
		end
	end,
})
