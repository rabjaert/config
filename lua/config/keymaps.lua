-- General keymaps. Plugin keymaps live in their plugin file.
local map = vim.keymap.set

-- move-text (M-p / M-n in his Emacs)
map("n", "<M-p>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("n", "<M-n>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("v", "<M-p>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })
map("v", "<M-n>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })

-- rc/duplicate-line (C-, in his Emacs). Many terminals cannot send C-,
-- so <leader>, is a fallback.
local function duplicate_line()
	local col = vim.api.nvim_win_get_cursor(0)[2]
	vim.cmd("t.")
	local row = vim.api.nvim_win_get_cursor(0)[1]
	vim.api.nvim_win_set_cursor(0, { row, col })
end
map("n", "<C-,>", duplicate_line, { desc = "Duplicate line" })
map("n", "<leader>,", duplicate_line, { desc = "Duplicate line" })

----------------------------------------------------------------------
-- ThePrimeagen's remaps
----------------------------------------------------------------------
-- Move selected lines with J / K
map("x", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("x", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Join lines without moving the cursor
map("n", "J", "mzJ`z", { desc = "Join lines (keep cursor)" })

-- Keep the cursor centered when scrolling and searching
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous match (centered)" })

-- Paste over a selection without losing what you yanked
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })

-- Yank to the system clipboard
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to clipboard" })
map({ "n", "v" }, "<leader>p", [["+p]], { desc = "Paste from clipboard" })
map("n", "<leader>P", [["+P]], { desc = "Paste from clipboard above" })

-- Search and replace the word under the cursor in the whole file
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })

-- Make the current file executable
map("n", "<leader>X", "<cmd>!chmod +x %<cr>", { silent = true, desc = "chmod +x file" })

-- Q is left alone: Neovim's default replays the last recorded macro (3Q = three times)

----------------------------------------------------------------------
-- Your keymaps (merged from your old lua/keymaps.lua)
----------------------------------------------------------------------
-- Space is the leader, so it shouldn't also move the cursor
map("n", "<Space>", "<Nop>", { desc = "Leader" })

-- Disable arrow keys (force hjkl)
for _, key in ipairs({ "<Left>", "<Right>", "<Up>", "<Down>" }) do
	map("n", key, "<Nop>", { desc = "Disabled" })
end

-- Saving / quitting
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save" })
map({ "n", "i", "v" }, "<C-q>", "<cmd>q<cr>", { desc = "Quit window" })

-- Leave insert mode without reaching for Esc: press j then k quickly
map("i", "jk", "<Esc>", { desc = "Normal mode" })

-- Uppercase the word you just typed / are standing on (Caps Lock is Ctrl).
-- In insert mode you keep typing where you were. For a selection, use U.
map("i", "<C-g>u", "<Esc>gUiwgi", { desc = "Uppercase word" })
map("n", "<C-g>u", "gUiw", { desc = "Uppercase word" })
-- Same for lowercase. For a selection, use u.
map("i", "<C-g>l", "<Esc>guiwgi", { desc = "Lowercase word" })
map("n", "<C-g>l", "guiw", { desc = "Lowercase word" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
-- Note: in most terminals <Tab> and <C-i> are the same key, so this also
-- replaces <C-i> (jump forward). Ghostty can tell them apart.
map("n", "<Tab>", "<C-w>w", { desc = "Next window" })
map("n", "<S-Tab>", "<C-w>W", { desc = "Previous window" })

-- Window resizing (takes a count: 10<space>wl)
map("n", "<leader>wh", "<cmd>execute 'vertical resize -' . v:count1<cr>", { desc = "Shrink width" })
map("n", "<leader>wl", "<cmd>execute 'vertical resize +' . v:count1<cr>", { desc = "Grow width" })
map("n", "<leader>wj", "<cmd>execute 'resize +' . v:count1<cr>", { desc = "Grow height" })
map("n", "<leader>wk", "<cmd>execute 'resize -' . v:count1<cr>", { desc = "Shrink height" })
map("n", "<leader>w=", "<C-w>=", { desc = "Equalise windows" })
map("n", "<leader>wv", "<C-w>v", { desc = "Split vertically" })
map("n", "<leader>ws", "<C-w>s", { desc = "Split horizontally" })

-- Buffers (<space>b picks a buffer via fzf-lua)
map("n", "<leader><Tab>", "<C-^>", { desc = "Alternate buffer" })
map("n", "<leader>q", "<cmd>bd<cr>", { desc = "Close buffer" })
map("n", "<leader>N", "<cmd>enew<cr>", { desc = "New empty buffer" })

-- Quickfix: <space>Enter opens the entry in a split on the right
vim.api.nvim_create_autocmd("FileType", {
	pattern = "qf",
	callback = function()
		map("n", "<leader><CR>", "<C-w><CR><C-w>L", { buffer = true, desc = "Open in vsplit" })
	end,
})

-- Close the compile output window from anywhere (inside it, q does the same)
map("n", "<leader>k", function()
	local buf = vim.g.compilation_buffer
	if not buf then
		return
	end
	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		pcall(vim.api.nvim_win_close, win, true) -- fails harmlessly on the last window
	end
end, { desc = "Close compile window" })

map("n", "<leader>n", "<cmd>Home<cr>", { desc = "Home screen" })

-- Jump to a recent project (git repos of the files you opened last)
map("n", "<leader>j", function()
	require("config.dashboard").projects()
end, { desc = "Jump to project" })

-- Explorer (oil). `-` also opens oil in the current window.
map("n", "<leader>ee", "<cmd>Oil<cr>", { desc = "Explorer" })
map("n", "<leader>e.", "<cmd>split | Oil<cr>", { desc = "Explorer in hsplit" })
map("n", "<leader>e,", "<cmd>vsplit | Oil<cr>", { desc = "Explorer in vsplit" })

-- Set the working directory to the current file's folder (or the Oil folder)
map("n", "<leader>.", function()
	local dir
	if vim.bo.filetype == "oil" then
		dir = require("oil").get_current_dir()
	elseif vim.bo.buftype == "" then
		dir = vim.fn.expand("%:p:h")
	end
	if not dir or vim.fn.isdirectory(dir) == 0 then
		vim.notify("No folder for this buffer", vim.log.levels.WARN)
		return
	end
	vim.fn.chdir(dir)
	vim.notify("cwd: " .. vim.fn.getcwd())
end, { desc = "Set cwd to current folder" })

-- Terminal: one persistent shell, toggled in different layouts.
-- Inside it: Esc for normal mode, Ctrl-q to close.
local term_buf, term_win = nil, nil

local function toggle_terminal(cmd)
	if term_win and vim.api.nvim_win_is_valid(term_win) then
		local buf = vim.api.nvim_win_get_buf(term_win)
		if vim.bo[buf].buftype == "terminal" then
			if not pcall(vim.api.nvim_win_close, term_win, false) then
				-- From an empty buffer, # can be the terminal itself
				if vim.fn.bufnr("#") == buf or not pcall(vim.cmd, "buffer #") then
					vim.cmd("enew")
				end
			end
			term_win = nil
			return
		end
		term_win = nil
	end

	if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
		vim.cmd(cmd)
		vim.api.nvim_win_set_buf(0, term_buf)
	else
		vim.cmd(cmd)
		term_buf = vim.api.nvim_get_current_buf()
		vim.fn.jobstart(vim.o.shell, { term = true })
		-- Buffer-local, so Esc still closes fzf-lua (which also runs in a terminal)
		map("t", "<Esc>", [[<C-\><C-n>]], { buffer = term_buf, desc = "Exit terminal mode" })
		map("t", "<C-q>", [[<C-\><C-n><cmd>q<cr>]], { buffer = term_buf, desc = "Close terminal" })
	end

	term_win = vim.api.nvim_get_current_win()
	vim.cmd("startinsert")
end

map("n", "<leader>tt", function()
	toggle_terminal("enew")
end, { desc = "Terminal fullscreen" })
map("n", "<leader>t.", function()
	toggle_terminal("botright 15new")
end, { desc = "Terminal hsplit" })
map("n", "<leader>t,", function()
	toggle_terminal("botright vnew")
end, { desc = "Terminal vsplit" })

-- tmux: <space>T shows the same keys as the Ctrl-a menu (extras/tmux.conf) and
-- runs them, so `<space>Tc` does the same as `Ctrl-a c`.
if vim.env.TMUX then
	local here = { "-c", "#{pane_current_path}" }
	local tmux_keys = {
		{ "h", "Pane left", { "select-pane", "-L" } },
		{ "j", "Pane down", { "select-pane", "-D" } },
		{ "k", "Pane up", { "select-pane", "-U" } },
		{ "l", "Pane right", { "select-pane", "-R" } },
		{ "|", "Split side by side", { "split-window", "-h", unpack(here) } },
		{ "-", "Split top and bottom", { "split-window", "-v", unpack(here) } },
		{ "z", "Zoom pane", { "resize-pane", "-Z" } },
		{ "c", "New window", { "new-window", unpack(here) } },
		{ "n", "Next window", { "next-window" } },
		{ "p", "Previous window", { "previous-window" } },
		{ "s", "Switch session", { "choose-tree", "-Zs" } },
		{ "d", "Detach", { "detach-client" } },
	}
	for i = 1, 5 do
		table.insert(tmux_keys, { tostring(i), "Window " .. i, { "select-window", "-t", ":" .. i } })
	end
	for _, key in ipairs(tmux_keys) do
		local lhs = "<leader>T" .. key[1]:gsub("|", "<Bar>")
		map("n", lhs, function()
			vim.system({ "tmux", unpack(key[3]) })
		end, { desc = key[2] })
	end
end
