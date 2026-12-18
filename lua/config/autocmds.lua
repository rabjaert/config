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

-- Auto project root: when you open a file or browse a folder in Oil, cd to its
-- git repo, or outside git to the nearest folder with a project file. Keeps
-- compile mode's relative error paths (cargo prints them from the workspace
-- root) and fzf-lua searches pointing at the whole project.
local root_markers = { "Cargo.toml", "package.json", "tsconfig.json", "go.mod", "Makefile" }
local last_buf
vim.api.nvim_create_autocmd("BufEnter", {
	group = aug,
	callback = function(args)
		local path
		local name = vim.api.nvim_buf_get_name(args.buf)
		-- Check for Oil first: it sets its buftype only after BufEnter
		if vim.startswith(name, "oil://") then
			path = require("oil").get_current_dir(args.buf)
		elseif vim.bo[args.buf].buftype == "" then
			path = name
		end
		-- Skip terminals, compilation etc. Coming back to the same buffer from one
		-- of those also changes nothing, so a folder set with <space>. is kept.
		if not path or path == "" or args.buf == last_buf then
			return
		end
		last_buf = args.buf
		local root = vim.fs.root(path, ".git") or vim.fs.root(path, root_markers)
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
