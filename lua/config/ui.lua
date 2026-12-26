-- lua/config/ui.lua :: cursor shape, the statusline and the top bar.
--
-- Colours come from the active palette (lua/theme/palettes.lua). Nothing here
-- redefines a highlight group while you work: every mode has its own groups,
-- made once per colorscheme, so switching mode never repaints the screen.
--
--  NORMAL > master ↑1 ●2 ✚3 ?1 > src/main.rs  x2 !1        ✓ build  rust ␣4  rust_analyzer  +3 ~4 -1 < 34%  26:14 < 21:18
local api, uv = vim.api, vim.uv
local theme = require("theme")
local icons = require("config.icons")
local au = api.nvim_create_autocmd
local aug = api.nvim_create_augroup("ui", { clear = true })

local I = {
	branch = "\u{e0a0}",
	folder = "\u{f07b}",
	sepL = "\u{e0b4}", -- rounded block ends
	sepR = "\u{e0b6}",
	err = "\u{f057}",
	warn = "\u{f071}",
	info = "\u{f05a}",
	hint = "\u{f0eb}",
	lsp = "\u{f085}",
	clock = "\u{f017}",
	lock = "\u{f023}",
	rec = "\u{f111}",
	ok = "\u{f00c}",
	fail = "\u{f00d}",
	gear = "\u{f013}",
	pin = "\u{f08d}",
	added = "\u{f0fe}",
	changed = "\u{f14b}",
	removed = "\u{f146}",
	close = "\u{f0156}",
}
local spin_frames = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }

-- First letter of the mode -> label and which colour set to use
local modes = {
	n = { "NORMAL", "n" },
	i = { "INSERT", "i" },
	v = { "VISUAL", "v" },
	V = { "V-LINE", "v" },
	["\22"] = { "V-BLOCK", "v" },
	s = { "SELECT", "v" },
	S = { "S-LINE", "v" },
	R = { "REPLACE", "r" },
	c = { "COMMAND", "c" },
	t = { "TERMINAL", "t" },
}

local function esc(s)
	return (tostring(s):gsub("%%", "%%%%"))
end
local function redraw()
	vim.cmd.redrawstatus()
end

---------------------------------------------------------------------------
-- Cursor: shape and colour per mode
---------------------------------------------------------------------------
vim.opt.guicursor = {
	"n-c:block-nCursor",
	"i-ci-ve:ver25-iCursor",
	"v:block-vCursor",
	"r-cr-o:hor20-rCursor",
	"a:blinkwait700-blinkoff400-blinkon250",
}

---------------------------------------------------------------------------
-- Highlights (rebuilt only when the colorscheme changes)
---------------------------------------------------------------------------
local function set_highlights()
	local p = theme.palette()
	local glass = vim.g.theme_glass
	-- A palette can pick its own statusline colours with `stl`: the bar in the
	-- middle, the branch and position blocks, and the arrows between them.
	local s = p.stl or {}
	local bar = s.bar or (glass and "NONE" or p.bg0)
	local seg = s.seg and (glass and "NONE" or s.seg) or p.bg2
	local sep = s.sep or p.bg2
	local function hl(name, opts)
		api.nvim_set_hl(0, name, opts)
	end
	local function on_bar(name, fg, extra)
		hl(name, vim.tbl_extend("force", { fg = fg, bg = bar }, extra or {}))
	end
	local function on_seg(name, fg, extra)
		hl(name, vim.tbl_extend("force", { fg = fg, bg = seg }, extra or {}))
	end

	for key, color in pairs(p.mode) do
		hl("StlMode_" .. key, { fg = p.bg0, bg = color, bold = true })
		hl("StlModeToSeg_" .. key, { fg = color, bg = seg })
	end
	hl("StlSegToBar", { fg = sep, bg = bar })

	on_seg("StlAhead", p.teal)
	on_seg("StlStaged", p.green)
	on_seg("StlDirty", p.yellow)
	on_seg("StlUntracked", p.blue)
	on_seg("StlConflict", p.red, { bold = true })
	on_seg("StlStash", p.purple)
	on_seg("StlRemoved", p.red)
	on_seg("StlState", p.orange, { bold = true })

	on_bar("StlBar", p.dim)
	on_bar("StlDir", p.fg)
	on_bar("StlFile", p.bright, { bold = true })
	on_bar("StlFileMod", p.teal, { bold = true }) -- unsaved changes
	on_bar("StlMod", p.accent, { bold = true })
	on_bar("StlAdd", p.green)
	on_bar("StlChange", p.yellow)
	on_bar("StlScope", p.func)
	on_bar("StlDel", p.red)
	on_bar("StlPin", p.purple, { bold = true })
	on_bar("StlUnsaved", p.orange)
	on_bar("StlSel", p.accent2, { bold = true })
	on_bar("StlErr", p.red, { bold = true })
	on_bar("StlWarn", p.yellow, { bold = true })
	on_bar("StlInfo", p.blue)
	on_bar("StlHint", p.teal)
	on_bar("StlOk", p.green, { bold = true })
	on_bar("StlFail", p.red, { bold = true })
	on_bar("StlRun", p.yellow)
	on_bar("StlSpin", p.accent2)
	on_bar("StlText", p.dim)
	hl("StlRec", { fg = p.bg0, bg = p.red, bold = true })

	-- Top bar: the open file on the editor's background, the others darker.
	-- A file with errors or warnings gets its name in that colour.
	local top = glass and "NONE" or p.bg
	local rest = glass and "NONE" or p.bg0
	local sel = { bg = top, bold = true, italic = p.tab_italic }
	hl("TopFill", { bg = rest })
	hl("TopEmpty", { bg = top })
	hl("TopBuf", { fg = p.comment, bg = rest })
	hl("TopBufErr", { fg = theme.mix(p.red, p.bg, 0.7), bg = rest })
	hl("TopBufWarn", { fg = theme.mix(p.yellow, p.bg, 0.7), bg = rest })
	hl("TopBufMod", { fg = p.accent2, bg = rest })
	hl("TopBufClose", { fg = p.mute, bg = rest })
	hl("TopSel", vim.tbl_extend("force", sel, { fg = p.bright }))
	hl("TopSelErr", vim.tbl_extend("force", sel, { fg = p.red }))
	hl("TopSelWarn", vim.tbl_extend("force", sel, { fg = p.yellow }))
	hl("TopSelMark", { fg = p.accent, bg = top })
	hl("TopSelMod", { fg = p.accent2, bg = top })
	hl("TopSelClose", { fg = p.mute, bg = top })
	hl("TopInfo", { fg = p.mute, bg = rest })

	-- File icons, once for each place they are drawn
	for _, name in ipairs(icons.colors) do
		hl("StlIco_" .. name, { fg = p[name], bg = bar })
		hl("TopBufIco_" .. name, { fg = p[name], bg = rest })
		hl("TopSelIco_" .. name, { fg = p[name], bg = top })
	end
end

---------------------------------------------------------------------------
-- Git: repo state and the current file's diff, fetched in the background
---------------------------------------------------------------------------
local repos = {} -- root -> info
local totals = {} -- root -> { lines added, lines removed } against the last commit
local busy = {}

local function read_line(path)
	local f = io.open(path, "r")
	if not f then
		return nil
	end
	local line = f:read("*l")
	f:close()
	return line
end

-- What git is in the middle of, e.g. "rebase 2/5" or "merge".
local function repo_state(root)
	local dir = root .. "/.git"
	local st = uv.fs_stat(dir)
	if st and st.type == "file" then -- worktree or submodule
		local target = (read_line(dir) or ""):match("^gitdir: (.+)$")
		if not target then
			return nil
		end
		dir = target:sub(1, 1) == "/" and target or (root .. "/" .. target)
	end
	if uv.fs_stat(dir .. "/rebase-merge") then
		local n, total = read_line(dir .. "/rebase-merge/msgnum"), read_line(dir .. "/rebase-merge/end")
		return (n and total) and ("rebase " .. n .. "/" .. total) or "rebase"
	elseif uv.fs_stat(dir .. "/rebase-apply") then
		local n, total = read_line(dir .. "/rebase-apply/next"), read_line(dir .. "/rebase-apply/last")
		return (n and total) and ("rebase " .. n .. "/" .. total) or "rebase"
	elseif uv.fs_stat(dir .. "/MERGE_HEAD") then
		return "merge"
	elseif uv.fs_stat(dir .. "/CHERRY_PICK_HEAD") then
		return "cherry-pick"
	elseif uv.fs_stat(dir .. "/REVERT_HEAD") then
		return "revert"
	elseif uv.fs_stat(dir .. "/BISECT_LOG") then
		return "bisect"
	end
end

local function parse_status(out, root)
	local info = { branch = "?", ahead = 0, behind = 0, staged = 0, dirty = 0, untracked = 0, conflicts = 0, stash = 0 }
	local oid
	for line in out:gmatch("[^\n]+") do
		local c = line:sub(1, 1)
		if c == "#" then
			local key, val = line:match("^# (%S+) (.*)$")
			if key == "branch.head" then
				info.branch = val
			elseif key == "branch.oid" then
				oid = val:sub(1, 7)
			elseif key == "branch.ab" then
				info.ahead = tonumber(val:match("%+(%d+)")) or 0
				info.behind = tonumber(val:match("%-(%d+)")) or 0
			elseif key == "stash" then
				info.stash = tonumber(val) or 0
			end
		elseif c == "1" or c == "2" then
			if line:sub(3, 3) ~= "." then
				info.staged = info.staged + 1
			end
			if line:sub(4, 4) ~= "." then
				info.dirty = info.dirty + 1
			end
		elseif c == "u" then
			info.conflicts = info.conflicts + 1
		elseif c == "?" then
			info.untracked = info.untracked + 1
		end
	end
	if info.branch == "(detached)" then
		info.branch = "@" .. (oid or "detached")
	end
	info.state = repo_state(root)
	return info
end

local function git_refresh(buf)
	if not api.nvim_buf_is_valid(buf) then
		return
	end
	local name = api.nvim_buf_get_name(buf)
	local path
	if vim.startswith(name, "oil://") then
		local ok, dir = pcall(function()
			return require("oil").get_current_dir(buf)
		end)
		path = ok and dir or nil
	elseif vim.bo[buf].buftype == "" and name ~= "" then
		path = name
	end
	local root = vim.fs.root(path or vim.fn.getcwd(), ".git")
	vim.b[buf].git_root = root
	if not root then
		return
	end

	if busy[root] then
		return
	end
	busy[root] = true
	vim.system(
		{ "git", "-C", root, "--no-optional-locks", "diff", "--shortstat", "HEAD" },
		{ text = true },
		function(r)
			local out = r.stdout or ""
			local added = tonumber(out:match("(%d+) insertion")) or 0
			local removed = tonumber(out:match("(%d+) deletion")) or 0
			vim.schedule(function()
				totals[root] = { added, removed }
				redraw()
			end)
		end
	)
	vim.system(
		{ "git", "-C", root, "--no-optional-locks", "status", "--porcelain=v2", "--branch", "--show-stash" },
		{ text = true },
		function(r)
			busy[root] = nil
			if r.code ~= 0 then
				return
			end
			local info = parse_status(r.stdout or "", root)
			vim.schedule(function()
				repos[root] = info
				redraw()
			end)
		end
	)
end

---------------------------------------------------------------------------
-- Live state kept up to date by autocmds, so the statusline only reads it
---------------------------------------------------------------------------
local spin = { i = 1, timer = nil, jobs = {} }
local build -- { code = number|string } after the last :Compile
local modified_total = 0
local sysinfo = "" -- CPU and memory in use, as extras/sysinfo.sh prints them
local path_cache, cwd_tail = {}, nil

local function count_modified()
	local n = 0
	for _, b in ipairs(api.nvim_list_bufs()) do
		if vim.bo[b].buflisted and vim.bo[b].modified and vim.bo[b].buftype == "" then
			n = n + 1
		end
	end
	modified_total = n
end

local function lsp_names(buf)
	if not api.nvim_buf_is_valid(buf) then
		return
	end
	local names = {}
	for _, c in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
		names[#names + 1] = c.name
	end
	vim.b[buf].stl_lsp = #names > 0 and table.concat(names, " ") or nil
end

---------------------------------------------------------------------------
-- Statusline segments
---------------------------------------------------------------------------
-- `in_mode` is the highlight that writes in the mode's colour on a block.
local function seg_git(in_mode)
	local g = repos[vim.b.git_root or ""]
	if not g then
		cwd_tail = cwd_tail or esc(vim.fn.fnamemodify(vim.fn.getcwd(), ":t"))
		return in_mode .. " " .. I.folder .. " " .. cwd_tail .. " "
	end
	local s = { in_mode, " ", I.branch, " ", esc(g.branch) }
	if g.state then
		s[#s + 1] = " %#StlState#" .. g.state
	end
	if g.ahead > 0 then
		s[#s + 1] = " %#StlAhead#↑" .. g.ahead
	end
	if g.behind > 0 then
		s[#s + 1] = " %#StlAhead#↓" .. g.behind
	end
	if g.conflicts > 0 then
		s[#s + 1] = " %#StlConflict#✖" .. g.conflicts
	end
	if g.staged > 0 then
		s[#s + 1] = " %#StlStaged#●" .. g.staged
	end
	if g.dirty > 0 then
		s[#s + 1] = " %#StlDirty#✚" .. g.dirty
	end
	if g.untracked > 0 then
		s[#s + 1] = " %#StlUntracked#?" .. g.untracked
	end
	if g.stash > 0 then
		s[#s + 1] = " %#StlStash#≡" .. g.stash
	end
	-- lines added and removed in the whole repo since the last commit
	local t = totals[vim.b.git_root]
	if t and t[1] > 0 then
		s[#s + 1] = "  %#StlStaged#+" .. t[1]
	end
	if t and t[2] > 0 then
		s[#s + 1] = " %#StlRemoved#-" .. t[2]
	end
	s[#s + 1] = " "
	return table.concat(s)
end

-- Icon, folder and file name. The name turns teal while it has unsaved changes.
local function seg_file()
	local name = api.nvim_buf_get_name(0)
	if name == "" then
		local ft = vim.bo.filetype
		return "%#StlDir#" .. (ft == "dashboard" and "home" or (ft ~= "" and ft or "[scratch]"))
	end
	if vim.bo.buftype == "terminal" then
		return "%#StlDir#" .. (vim.bo.filetype == "fzf" and "search" or "terminal")
	end
	local buf = api.nvim_get_current_buf()
	local c = path_cache[buf]
	if not c or c.name ~= name then
		local dir = vim.fn.fnamemodify(name, ":~:.:h")
		local tail = vim.fn.fnamemodify(name, ":t")
		local icon, color = icons.get(tail)
		if vim.startswith(name, "oil://") then
			icon, color = I.folder, "blue"
		end
		c = {
			name = name,
			rel = vim.fn.fnamemodify(name, ":."),
			dir = "%#StlIco_" .. color .. "#" .. icon .. " %#StlDir#" .. ((dir == ".") and "" or (esc(dir) .. "/")),
			tail = esc(tail),
		}
		path_cache[buf] = c
	end
	local s = c.dir .. (vim.bo.modified and "%#StlFileMod#" or "%#StlFile#") .. c.tail
	if vim.bo.readonly or not vim.bo.modifiable then
		s = s .. " %#StlMod#" .. I.lock
	end

	-- Harpoon slot of this file, if it is pinned (never loads harpoon itself)
	local harpoon = package.loaded["harpoon"]
	if harpoon then
		local ok, items = pcall(function()
			return harpoon:list().items
		end)
		if ok and items then
			for i, item in ipairs(items) do
				if item.value == c.rel then
					s = s .. "  %#StlPin#" .. I.pin .. " " .. i
					break
				end
			end
		end
	end

	local others = modified_total - (vim.bo.modified and vim.bo.buflisted and 1 or 0)
	if others > 0 then
		s = s .. "  %#StlUnsaved#+" .. others .. " unsaved"
	end
	return s
end

-- The function the cursor is in, with the class, impl or module around it:
-- "Parser > parse_expr". Read from the tree-sitter syntax tree.
local scope_kinds = {
	function_declaration = true,
	function_definition = true,
	function_item = true,
	method_definition = true,
	method_declaration = true,
	class_declaration = true,
	class_definition = true,
	interface_declaration = true,
	impl_item = true,
	struct_item = true,
	enum_item = true,
	trait_item = true,
	mod_item = true,
}
local function scope_names()
	local names = {}
	local node = vim.treesitter.get_node()
	while node do
		local kind, named = node:type(), nil
		if scope_kinds[kind] then
			named = node
		elseif kind == "arrow_function" or kind == "function_expression" then
			local parent = node:parent() -- const name = () => ...
			named = (parent and parent:type() == "variable_declarator") and parent or nil
		end
		local id = named and (named:field("name")[1] or named:field("type")[1])
		if id then
			local text = vim.treesitter.get_node_text(id, 0):match("^[^\n]*")
			table.insert(names, 1, esc(text:sub(1, 40)))
		end
		node = node:parent()
	end
	return names
end
local function seg_scope()
	if vim.bo.buftype ~= "" then
		return ""
	end
	local ok, names = pcall(scope_names) -- no parser for this file type: show nothing
	if not ok or #names == 0 then
		return ""
	end
	return " %#StlText# \u{e0b5} %#StlScope#" .. table.concat(names, "%#StlText# \u{e0b5} %#StlScope#")
end

local function seg_selection(m)
	if m ~= "v" and m ~= "V" and m ~= "\22" then
		return ""
	end
	local lines = math.abs(vim.fn.line("v") - vim.fn.line(".")) + 1
	local text
	if m == "\22" then
		text = lines .. "x" .. (math.abs(vim.fn.virtcol("v") - vim.fn.virtcol(".")) + 1)
	elseif m == "v" and lines == 1 then
		text = (math.abs(vim.fn.col("v") - vim.fn.col(".")) + 1) .. " chars"
	else
		text = lines .. " lines"
	end
	return "  %#StlSel#" .. text
end

local function seg_rec()
	local r = vim.fn.reg_recording()
	if r == "" then
		return ""
	end
	return "%#StlRec# " .. I.rec .. " REC @" .. r .. " %#StlBar# "
end

local function seg_spinner()
	local _, job = next(spin.jobs)
	if not job then
		return ""
	end
	return "%#StlSpin#" .. spin_frames[spin.i] .. " " .. esc(job.title) .. "  "
end

local function seg_build()
	if vim.g.compile_job_id then
		return "%#StlRun#" .. I.gear .. " building  "
	end
	if not build then
		return ""
	end
	if build.code == 0 then
		return "%#StlOk#" .. I.ok .. " build  "
	end
	return "%#StlFail#" .. I.fail .. " build (" .. tostring(build.code) .. ")  "
end

local function seg_diag()
	local n, S = vim.diagnostic.count(0), vim.diagnostic.severity
	local s = ""
	if (n[S.ERROR] or 0) > 0 then
		s = s .. " %#StlErr#" .. I.err .. " " .. n[S.ERROR]
	end
	if (n[S.WARN] or 0) > 0 then
		s = s .. " %#StlWarn#" .. I.warn .. " " .. n[S.WARN]
	end
	if (n[S.INFO] or 0) > 0 then
		s = s .. " %#StlInfo#" .. I.info .. " " .. n[S.INFO]
	end
	if (n[S.HINT] or 0) > 0 then
		s = s .. " %#StlHint#" .. I.hint .. " " .. n[S.HINT]
	end
	return s ~= "" and (" " .. s) or ""
end

-- Lines added, changed and removed in this file since the last commit
-- (counted by gitsigns, the same changes it marks beside the line numbers).
local function seg_diff()
	local d = vim.b.gitsigns_status_dict
	if not d then
		return ""
	end
	local s = ""
	if (d.added or 0) > 0 then
		s = s .. "%#StlAdd#" .. I.added .. " " .. d.added .. " "
	end
	if (d.changed or 0) > 0 then
		s = s .. "%#StlChange#" .. I.changed .. " " .. d.changed .. " "
	end
	if (d.removed or 0) > 0 then
		s = s .. "%#StlDel#" .. I.removed .. " " .. d.removed .. " "
	end
	return s
end

-- Filetype, indent, and the encoding/line endings only when they are unusual.
local function seg_meta()
	local ft = vim.bo.filetype
	if ft == "" or vim.bo.buftype ~= "" then
		return ""
	end
	local s = ft .. " " .. (vim.bo.expandtab and ("␣" .. vim.fn.shiftwidth()) or ("⇥" .. vim.bo.tabstop))
	local enc = vim.bo.fileencoding
	if enc ~= "" and enc ~= "utf-8" then
		s = s .. " " .. enc
	end
	if vim.bo.fileformat ~= "unix" then
		s = s .. " " .. vim.bo.fileformat
	end
	return "%#StlText#" .. esc(s) .. "  "
end

function _G.statusline()
	local m = api.nvim_get_mode().mode:sub(1, 1)
	local mode = modes[m] or modes.n
	local k = mode[2]
	local cols = vim.o.columns
	local lsp = cols >= 130 and vim.b.stl_lsp or nil
	local in_mode = "%#StlModeToSeg_" .. k .. "#"

	return table.concat({
		-- left: mode, branch, file
		"%#StlMode_",
		k,
		"# ",
		mode[1],
		" ",
		in_mode,
		I.sepL,
		seg_git(in_mode),
		"%#StlSegToBar#",
		I.sepL,
		"%#StlBar# ",
		seg_rec(),
		seg_file(),
		cols >= 100 and seg_scope() or "",
		seg_diag(),
		seg_selection(m),
		-- right: what is running, the file's changes, position, clock.
		-- When the window is too narrow this side is cut first.
		"%#StlBar#%<%=",
		seg_spinner(),
		(m == "v" or m == "V" or m == "\22") and "" or "%#StlText#%S ",
		seg_build(),
		cols >= 150 and seg_meta() or "",
		lsp and ("%#StlText#" .. I.lsp .. " " .. esc(lsp) .. "  ") or "",
		(cols >= 120 and sysinfo ~= "") and ("%#StlText#" .. esc(sysinfo) .. "  ") or "",
		seg_diff(),
		"%#StlSegToBar#",
		I.sepR,
		in_mode,
		" %p%%  %l:%c ",
		cols >= 100 and (I.sepR .. "%#StlMode_" .. k .. "# " .. I.clock .. " " .. os.date("%H:%M") .. " ") or "",
	})
end
---------------------------------------------------------------------------
-- Top bar: the open files as small tabs, the current one lit up.
-- Turn it off with `vim.o.showtabline = 0`.
---------------------------------------------------------------------------
function _G.topbar()
	local current = api.nvim_get_current_buf()
	local items, seen = {}, {}
	for _, b in ipairs(api.nvim_list_bufs()) do
		if vim.bo[b].buflisted and vim.bo[b].buftype == "" then
			local name = api.nvim_buf_get_name(b)
			local tail = name == "" and "[new]" or vim.fn.fnamemodify(name, ":t")
			seen[tail] = (seen[tail] or 0) + 1
			items[#items + 1] = { buf = b, name = name, tail = tail }
		end
	end
	if #items == 0 then
		return "%#TopEmpty#"
	end
	-- Two files with the same name: show their folder too
	for _, it in ipairs(items) do
		if seen[it.tail] > 1 and it.name ~= "" then
			it.tail = vim.fn.fnamemodify(it.name, ":h:t") .. "/" .. it.tail
		end
	end

	-- Icon, and the errors or warnings in the file (the worst kind only)
	local S = vim.diagnostic.severity
	for _, it in ipairs(items) do
		it.icon, it.color = icons.get(vim.fn.fnamemodify(it.name, ":t"))
		local n = vim.diagnostic.count(it.buf)
		if (n[S.ERROR] or 0) > 0 then
			it.level, it.diag = "Err", " " .. I.err .. " " .. n[S.ERROR]
		elseif (n[S.WARN] or 0) > 0 then
			it.level, it.diag = "Warn", " " .. I.warn .. " " .. n[S.WARN]
		else
			it.level, it.diag = "", ""
		end
	end

	-- Keep the current file in view when there are more tabs than fit
	local width, first, cur = vim.o.columns - 12, 1, 1
	for i, it in ipairs(items) do
		it.width = vim.fn.strdisplaywidth(it.tail .. it.diag) + 10
		if it.buf == current then
			cur = i
		end
	end
	local used = 0
	for i = math.min(cur, #items), 1, -1 do
		used = used + items[i].width
		if used > width then
			break
		end
		first = i
	end

	local out, shown = {}, 0
	for i = first, #items do
		local it = items[i]
		shown = shown + it.width
		if shown > width and i > cur then
			break
		end
		-- ▎  icon name  x 2  ●   (● unsaved, otherwise a dim x)
		local kind = it.buf == current and "%#TopSel" or "%#TopBuf"
		out[#out + 1] = table.concat({
			it.buf == current and "%#TopSelMark#▎" or "%#TopBuf# ",
			kind,
			"Ico_",
			it.color,
			"#  ",
			it.icon,
			" ",
			kind,
			it.level,
			"#",
			esc(it.tail .. it.diag),
			"  ",
			kind,
			vim.bo[it.buf].modified and "Mod#●" or ("Close#" .. I.close),
			"  ",
		})
	end
	local tabs = vim.fn.tabpagenr("$")
	return table.concat(out)
		.. "%#TopFill#%=%#TopInfo#"
		.. (first > 1 and "‹ " or "")
		.. (tabs > 1 and ("tab " .. vim.fn.tabpagenr() .. "/" .. tabs .. " ") or "")
end
vim.opt.tabline = "%!v:lua.topbar()"
vim.opt.showtabline = 2

vim.opt.statusline = "%!v:lua.statusline()"
vim.opt.showcmdloc = "statusline"
vim.opt.showmode = false
vim.opt.shortmess:append("q") -- the bar already shows REC @x

---------------------------------------------------------------------------
-- Autocmds and timers
---------------------------------------------------------------------------
au("ColorScheme", { group = aug, callback = set_highlights })
au({ "ModeChanged", "RecordingEnter" }, { group = aug, callback = redraw })
au("DiagnosticChanged", {
	group = aug,
	callback = function()
		redraw()
		vim.cmd.redrawtabline() -- the tabs show each file's errors
	end,
})
au("User", { group = aug, pattern = "GitSignsUpdate", callback = redraw })
au("RecordingLeave", {
	group = aug,
	callback = function()
		vim.schedule(redraw) -- reg_recording() is still set inside the event
	end,
})

au({ "BufEnter", "BufWritePost", "FocusGained", "TermLeave", "ShellCmdPost" }, {
	group = aug,
	callback = function(a)
		git_refresh(a.buf)
	end,
})
au("User", {
	group = aug,
	pattern = { "NeogitStatusRefreshed", "NeogitCommitComplete", "NeogitPushComplete", "NeogitPullComplete" },
	callback = function()
		git_refresh(api.nvim_get_current_buf())
	end,
})

au({ "LspAttach", "LspDetach" }, {
	group = aug,
	callback = function(a)
		vim.schedule(function() -- on detach the client is still listed inside the event
			lsp_names(a.buf)
			redraw()
		end)
	end,
})

au({ "BufModifiedSet", "BufWritePost", "BufDelete", "BufAdd" }, {
	group = aug,
	callback = function()
		vim.schedule(function()
			count_modified()
			redraw()
			vim.cmd.redrawtabline()
		end)
	end,
})

au("DirChanged", {
	group = aug,
	callback = function()
		path_cache, cwd_tail = {}, nil
	end,
})
au({ "BufFilePost", "BufWipeout" }, {
	group = aug,
	callback = function(a)
		path_cache[a.buf] = nil
	end,
})

-- Result of <space>c / <space>r (compile-mode)
au("User", {
	group = aug,
	pattern = "CompilationFinished",
	callback = function(a)
		build = { code = (a.data and a.data.code) or 0 }
		vim.schedule(redraw)
	end,
})
au("User", {
	group = aug,
	pattern = "CompilationInterrupted",
	callback = function()
		build = { code = "stopped" }
		vim.schedule(redraw)
	end,
})

-- LSP progress spinner: the timer only runs while a server reports work, and
-- a job that never reports its end is dropped after 30 s.
au("LspProgress", {
	group = aug,
	callback = function(a)
		local params = a.data.params
		local value = params.value or {}
		local key = a.data.client_id .. ":" .. tostring(params.token)
		if value.kind == "end" then
			spin.jobs[key] = nil
		else
			local old = spin.jobs[key]
			spin.jobs[key] = { title = value.title or (old and old.title) or value.message or "working", at = uv.now() }
		end
		if next(spin.jobs) and not spin.timer then
			spin.timer = uv.new_timer()
			spin.timer:start(
				0,
				80,
				vim.schedule_wrap(function()
					spin.i = spin.i % #spin_frames + 1
					local now = uv.now()
					for job_key, job in pairs(spin.jobs) do
						if now - job.at > 30000 then
							spin.jobs[job_key] = nil
						end
					end
					if not next(spin.jobs) and spin.timer then
						spin.timer:stop()
						spin.timer:close()
						spin.timer = nil
					end
					redraw()
				end)
			)
		elseif not next(spin.jobs) and spin.timer then
			spin.timer:stop()
			spin.timer:close()
			spin.timer = nil
			redraw()
		end
	end,
})

-- Clock: redraw once a minute, on the minute.
local clock = uv.new_timer()
local function arm_clock()
	clock:start(
		(60 - tonumber(os.date("%S"))) * 1000 + 50,
		0,
		vim.schedule_wrap(function()
			redraw()
			arm_clock()
		end)
	)
end
arm_clock()

-- CPU, memory and battery: the same numbers as the tmux bar, from the same
-- script, fetched every 5 seconds. Off by default, since tmux shows them:
-- `vim.g.stl_sysinfo = true` in lua/config/options.lua turns them on here
-- (shown when the window is 120 wide or more).
local sys_script = vim.fn.stdpath("config") .. "/extras/sysinfo.sh"
if vim.g.stl_sysinfo and vim.fn.executable(sys_script) == 1 then
	uv.new_timer():start(
		0,
		5000,
		vim.schedule_wrap(function()
			vim.system({ sys_script }, { text = true }, function(r)
				if r.code == 0 and r.stdout ~= sysinfo then
					sysinfo = r.stdout
					vim.schedule(redraw)
				end
			end)
		end)
	)
end

set_highlights()
