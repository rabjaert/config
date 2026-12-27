-- Home screen, shown when Neovim starts without a file (`nvim`, not `nvim .`).
-- Open it again with <space>n or :Home. No plugin: a scratch buffer with keymaps.
local api = vim.api
local theme = require("theme")
local M = {}

-- "ANSI Shadow" letters, six rows each
local font = {
	L = { "██╗     ", "██║     ", "██║     ", "██║     ", "███████╗", "╚══════╝" },
	U = { "██╗   ██╗", "██║   ██║", "██║   ██║", "██║   ██║", "╚██████╔╝", " ╚═════╝ " },
	N = { "███╗   ██╗", "████╗  ██║", "██╔██╗ ██║", "██║╚██╗██║", "██║ ╚████║", "╚═╝  ╚═══╝" },
	D = { "██████╗ ", "██╔══██╗", "██║  ██║", "██║  ██║", "██████╔╝", "╚═════╝ " },
	E = { "███████╗", "██╔════╝", "█████╗  ", "██╔══╝  ", "███████╗", "╚══════╝" },
	B = { "██████╗ ", "██╔══██╗", "██████╔╝", "██╔══██╗", "██████╔╝", "╚═════╝ " },
	Y = { "██╗   ██╗", "╚██╗ ██╔╝", " ╚████╔╝ ", "  ╚██╔╝  ", "   ██║   ", "   ╚═╝   " },
}
local word = "LUNDEBY"

local function header()
	local rows = {}
	for r = 1, 6 do
		local row = {}
		for ch in word:gmatch(".") do
			row[#row + 1] = font[ch][r]
		end
		rows[r] = table.concat(row)
	end
	return rows
end

---Recent git repositories, taken from the files you opened last.
function M.projects()
	local seen, list = {}, {}
	for _, file in ipairs(vim.v.oldfiles) do
		if #list >= 30 then
			break
		end
		if file:sub(1, 1) == "/" then
			local root = vim.fs.root(file, ".git")
			if root and not seen[root] then
				seen[root] = true
				list[#list + 1] = vim.fn.fnamemodify(root, ":~")
			end
		end
	end
	if #list == 0 then
		vim.notify("No recent projects yet")
		return
	end
	require("fzf-lua").fzf_exec(list, {
		prompt = "Projects> ",
		winopts = { height = 0.45, width = 0.5, title = " Projects " },
		actions = {
			["default"] = function(selected)
				if not selected or not selected[1] then
					return
				end
				local dir = vim.fn.expand(selected[1])
				vim.cmd.cd(vim.fn.fnameescape(dir))
				require("oil").open(dir)
			end,
		},
	})
end

local config = vim.fn.stdpath("config")
local items = {
	{ "f", "\u{f15b}", "Find file", function() vim.cmd("FzfLua files") end },
	{ "r", "\u{f1da}", "Recent files", function() vim.cmd("FzfLua oldfiles") end },
	{ "/", "\u{f002}", "Search in project", function() vim.cmd("FzfLua live_grep") end },
	{ "p", "\u{f07b}", "Projects", M.projects },
	{ "e", "\u{f07c}", "Browse files", function() vim.cmd("Oil") end },
	{ "g", "\u{f126}", "Git status", function() vim.cmd("Neogit") end },
	{ "k", "\u{f11c}", "Edit keybindings", function() vim.cmd.edit(config .. "/lua/config/keymaps.lua") end },
	{ "c", "\u{f013}", "Edit config", function() vim.cmd.cd(config) require("oil").open(config) end },
	{ "l", "\u{f1e6}", "Plugins", function() vim.cmd("Lazy") end },
	{ "q", "\u{f011}", "Quit", function() vim.cmd("qa") end },
}
local MENU_WIDTH = 38

local ns = api.nvim_create_namespace("dashboard")

local function set_highlights()
	local p = theme.palette
	for r = 1, 6 do
		api.nvim_set_hl(0, "DashHeader" .. r, { fg = theme.mix(p.banner[2], p.banner[1], (r - 1) / 5), bold = true })
	end
	api.nvim_set_hl(0, "DashIcon", { fg = p.accent2 })
	api.nvim_set_hl(0, "DashText", { fg = p.fg })
	api.nvim_set_hl(0, "DashKey", { fg = p.accent, bold = true })
	api.nvim_set_hl(0, "DashFooter", { fg = p.comment, italic = true })
end

local function footer()
	local v = vim.version()
	local s = string.format("Neovim %d.%d.%d", v.major, v.minor, v.patch)
	local ok, lazy = pcall(require, "lazy")
	if ok then
		local stats = lazy.stats()
		s = s .. string.format("  ·  %d plugins", stats.count)
		if stats.startuptime and stats.startuptime > 0 then
			s = s .. string.format("  ·  ready in %d ms", math.floor(stats.startuptime + 0.5))
		end
	end
	return s
end

local function render(buf, win)
	if not (api.nvim_buf_is_valid(buf) and api.nvim_win_is_valid(win)) then
		return
	end
	local width, height = api.nvim_win_get_width(win), api.nvim_win_get_height(win)
	local function center(text)
		return string.rep(" ", math.max(0, math.floor((width - vim.fn.strdisplaywidth(text)) / 2)))
	end

	local lines, marks = {}, {} -- marks: { line, col_start, col_end, group }
	local function add(text, pad)
		lines[#lines + 1] = pad .. text
		return #lines - 1, #pad
	end

	local head = header()
	local body = #head + 2 + #items * 2 + 2
	for _ = 1, math.max(0, math.floor((height - body) / 2) - 1) do
		lines[#lines + 1] = ""
	end

	local narrow = vim.fn.strdisplaywidth(head[1]) + 2 > width
	if narrow then
		local l, c = add(word, center(word))
		marks[#marks + 1] = { l, c, -1, "DashHeader1" }
	else
		for r, text in ipairs(head) do
			local l, c = add(text, center(text))
			marks[#marks + 1] = { l, c, -1, "DashHeader" .. r }
		end
	end
	lines[#lines + 1] = ""
	lines[#lines + 1] = ""

	local pad = string.rep(" ", math.max(0, math.floor((width - MENU_WIDTH) / 2)))
	local first_item
	for _, item in ipairs(items) do
		local key, icon, label = item[1], item[2], item[3]
		local left = icon .. "  " .. label
		local gap = string.rep(" ", MENU_WIDTH - vim.fn.strdisplaywidth(left) - #key)
		local l, c = add(left .. gap .. key, pad)
		first_item = first_item or (l + 1)
		item.line = l + 1
		marks[#marks + 1] = { l, c, c + #icon, "DashIcon" }
		marks[#marks + 1] = { l, c + #icon, c + #left, "DashText" }
		marks[#marks + 1] = { l, c + #left + #gap, -1, "DashKey" }
		lines[#lines + 1] = ""
	end

	lines[#lines + 1] = ""
	local foot = footer()
	local l, c = add(foot, center(foot))
	marks[#marks + 1] = { l, c, -1, "DashFooter" }

	vim.bo[buf].modifiable = true
	api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false
	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	for _, m in ipairs(marks) do
		api.nvim_buf_set_extmark(buf, ns, m[1], m[2], {
			end_row = m[1],
			end_col = m[3] == -1 and #lines[m[1] + 1] or m[3],
			hl_group = m[4],
		})
	end

	-- Keep the cursor on a menu line
	local cur = api.nvim_win_get_cursor(win)[1]
	local on_item = false
	for _, item in ipairs(items) do
		on_item = on_item or item.line == cur
	end
	if not on_item and first_item then
		api.nvim_win_set_cursor(win, { first_item, #pad })
	end
	vim.b[buf].dash_col = #pad
end

function M.open()
	local previous = api.nvim_get_current_buf()
	local buf = api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].swapfile = false
	api.nvim_win_set_buf(0, buf)
	vim.bo[buf].filetype = "dashboard"
	local win = api.nvim_get_current_win()

	-- The empty buffer Neovim starts with is no longer needed
	if
		api.nvim_buf_is_valid(previous)
		and api.nvim_buf_get_name(previous) == ""
		and not vim.bo[previous].modified
		and api.nvim_buf_line_count(previous) == 1
		and api.nvim_buf_get_lines(previous, 0, 1, false)[1] == ""
	then
		pcall(api.nvim_buf_delete, previous, {})
	end

	local opts = {
		number = false,
		relativenumber = false,
		cursorline = false,
		list = false,
		wrap = false,
		spell = false,
		colorcolumn = "",
		signcolumn = "no",
		foldcolumn = "0",
	}
	for name, value in pairs(opts) do
		api.nvim_set_option_value(name, value, { scope = "local", win = win })
	end

	set_highlights()
	render(buf, win)

	local function map(lhs, rhs)
		vim.keymap.set("n", lhs, rhs, { buffer = buf, nowait = true, silent = true })
	end
	for _, item in ipairs(items) do
		map(item[1], item[4])
	end
	local function move(step)
		local cur = api.nvim_win_get_cursor(0)[1]
		local idx = 1
		for i, item in ipairs(items) do
			if item.line == cur then
				idx = i
			end
		end
		local target = items[(idx - 1 + step) % #items + 1]
		api.nvim_win_set_cursor(0, { target.line, vim.b[buf].dash_col or 0 })
	end
	map("j", function() move(1) end)
	map("k", function() move(-1) end)
	map("<Down>", function() move(1) end)
	map("<Up>", function() move(-1) end)
	map("<CR>", function()
		local cur = api.nvim_win_get_cursor(0)[1]
		for _, item in ipairs(items) do
			if item.line == cur then
				return item[4]()
			end
		end
	end)

	local group = api.nvim_create_augroup("dashboard_" .. buf, { clear = true })
	api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
		group = group,
		callback = function()
			local w = vim.fn.bufwinid(buf)
			if w ~= -1 then
				render(buf, w)
			end
		end,
	})
	api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = set_highlights,
	})
	-- Startup time is only known once lazy.nvim has finished
	api.nvim_create_autocmd("User", {
		group = group,
		pattern = "LazyVimStarted",
		callback = function()
			local w = vim.fn.bufwinid(buf)
			if w ~= -1 then
				render(buf, w)
			end
		end,
	})
	api.nvim_create_autocmd("BufWipeout", {
		group = group,
		buffer = buf,
		callback = function()
			pcall(api.nvim_del_augroup_by_id, group)
		end,
	})
end

api.nvim_create_user_command("Home", M.open, { desc = "Open the home screen" })

-- Show it at startup when no file, directory or piped input was given
api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		if vim.fn.argc() > 0 or vim.bo.filetype ~= "" or vim.bo.modified then
			return
		end
		if api.nvim_buf_get_name(0) ~= "" or api.nvim_buf_line_count(0) > 1 then
			return
		end
		if api.nvim_buf_get_lines(0, 0, 1, false)[1] ~= "" then
			return
		end
		M.open()
	end,
})

return M
