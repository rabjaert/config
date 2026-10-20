-- =============================================================================
-- keymaps.lua
-- All keybindings in one place, including LSP (via set_lsp_keymaps).
-- =============================================================================

local M = {}

local map = function(mode, k, v, desc, opts)
	local options = vim.tbl_extend("force", { noremap = true, silent = true, desc = desc }, opts or {})
	vim.keymap.set(mode, k, v, options)
end

-- =============================================================================
-- Leader
-- =============================================================================
vim.g.mapleader = " "
map("n", "<Space>", "<Nop>", "Disable Space (used as leader)")

-- =============================================================================
-- Disable arrow keys (force hjkl)
-- =============================================================================
map("n", "<Left>", "<Nop>", "Disabled")
map("n", "<Right>", "<Nop>", "Disabled")
map("n", "<Up>", "<Nop>", "Disabled")
map("n", "<Down>", "<Nop>", "Disabled")

-- =============================================================================
-- Completion menu navigation
-- =============================================================================
vim.keymap.set("i", "<Tab>", "pumvisible() ? '<C-n>' : '<Tab>'", { expr = true })
vim.keymap.set("i", "<S-Tab>", "pumvisible() ? '<C-p>' : '<S-Tab>'", { expr = true })
vim.keymap.set("i", "<CR>", "pumvisible() ? '<C-y>' : '<CR>'", { expr = true })

-- =============================================================================
-- Saving / quitting
-- =============================================================================
map({ "n", "i", "v" }, "<C-q>", "<cmd>q<cr><esc>", "Quit")
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", "Save")

-- =============================================================================
-- Window navigation
-- =============================================================================
map("n", "<C-h>", "<C-w>h", "Window left")
map("n", "<C-l>", "<C-w>l", "Window right")
map("n", "<C-j>", "<C-w>j", "Window down")
map("n", "<C-k>", "<C-w>k", "Window up")
map("n", "<Tab>", "<C-w>w", "Next window")
map("n", "<S-Tab>", "<C-w>W", "Prev window")

-- =============================================================================
-- Window resizing
-- =============================================================================
map("n", "<leader>wh", "<Cmd>execute 'vertical resize -' . v:count1<CR>", "Shrink width")
map("n", "<leader>wl", "<Cmd>execute 'vertical resize +' . v:count1<CR>", "Grow width")
map("n", "<leader>wj", "<Cmd>execute 'resize +' . v:count1<CR>", "Grow height")
map("n", "<leader>wk", "<Cmd>execute 'resize -' . v:count1<CR>", "Shrink height")
map("n", "<leader>w=", "<C-w>=", "Equalise windows")

-- =============================================================================
-- Buffers
-- =============================================================================
vim.keymap.set("n", "<leader>bb", function()
	vim.cmd("ls")
	local nr = vim.fn.input("Buffer: ")
	if nr ~= "" then
		vim.cmd("b " .. nr)
	end
end, { desc = "Pick buffer" })
map("n", "<leader><Tab>", "<C-^>", "Alternate buffer")
map("n", "<leader>q", ":bd<CR>", "Close buffer")
map("n", "<leader>wv", "<C-w>v", "Duplicate window (vsplit)")
map("n", "<leader>ws", "<C-w>s", "Duplicate window (hsplit)")

vim.api.nvim_create_autocmd("FileType", {
	pattern = "qf",
	callback = function()
		vim.keymap.set("n", "<leader><Enter>", "<C-w><Enter><C-w>L", { buffer = true })
	end,
})

-- =============================================================================
-- Explorer
-- =============================================================================
map("n", "<leader>ee", ":Ex<CR>", "Open Explorer")
map("n", "<leader>e.", ":new | Ex<CR>", "Explorer in hsplit")
map("n", "<leader>e,", ":vnew | Ex<CR>", "Explorer in vsplit")

-- =============================================================================
-- Find
-- =============================================================================
vim.keymap.set("n", "<leader>ff", ":find ", { desc = "Find file" })
vim.keymap.set("n", "<leader>fv", ":vsplit | find ", { desc = "Find file in vsplit" })
vim.keymap.set("n", "<leader>fh", ":split | find ", { desc = "Find file in hsplit" })

-- =============================================================================
-- Terminal (single persistent buffer, toggled in different layouts)
-- =============================================================================
local term_buf = nil
local term_win = nil

local function open_terminal(cmd)
	-- If window is open, close it
	if term_win and vim.api.nvim_win_is_valid(term_win) then
		vim.api.nvim_win_close(term_win, false)
		term_win = nil
		return
	end

	-- Create or reuse terminal buffer
	if not term_buf or not vim.api.nvim_buf_is_valid(term_buf) then
		vim.cmd(cmd)
		term_buf = vim.api.nvim_get_current_buf()
		vim.fn.termopen(vim.o.shell)
	else
		vim.cmd(cmd)
		vim.api.nvim_win_set_buf(0, term_buf)
	end

	term_win = vim.api.nvim_get_current_win()
	vim.cmd("startinsert")
end

map("n", "<leader>tt", function()
	open_terminal("enew")
end, "Terminal fullscreen")
map("n", "<leader>t.", function()
	open_terminal("new")
end, "Terminal hsplit")
map("n", "<leader>t,", function()
	open_terminal("vnew")
end, "Terminal vsplit")
map("t", "<C-q>", "<C-\\><C-n>:q!<CR>", "Quit terminal")
map("t", "<Esc>", "<C-\\><C-n>", "Exit terminal mode")

-- =============================================================================
-- LSP keymaps (buffer-local, called from LspAttach in init.lua)
-- =============================================================================
function M.set_lsp_keymaps(buf)
	local lmap = function(k, f, desc)
		vim.keymap.set("n", k, f, { buffer = buf, noremap = true, silent = true, desc = desc })
	end

	-- Navigation
	lmap("gd", vim.lsp.buf.definition, "LSP: Go to Definition")
	lmap("gD", vim.lsp.buf.declaration, "LSP: Go to Declaration")
	lmap("gr", vim.lsp.buf.references, "LSP: Find References")
	lmap("gi", vim.lsp.buf.implementation, "LSP: Go to Implementation")
	lmap("K", vim.lsp.buf.hover, "LSP: Hover Docs")

	-- Actions
	lmap("<leader>lr", vim.lsp.buf.rename, "LSP: Rename Symbol")
	lmap("<leader>la", vim.lsp.buf.code_action, "LSP: Code Action")
	lmap("<leader>lf", vim.lsp.buf.format, "LSP: Format Buffer")

	-- Diagnostics
	lmap("<leader>lq", function()
		vim.diagnostic.setqflist({ open = true })
	end, "LSP: All Diagnostics")
end

return M
