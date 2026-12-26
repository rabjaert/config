-- lua/config/ui.lua :: hacker edition
local api, uv = vim.api, vim.uv
local au = api.nvim_create_autocmd
local aug = api.nvim_create_augroup("ui", { clear = true })

local C = {
	bar = "#0e0e0e",
	seg = "#262626",
	fg = "#e4e4ef",
	dim = "#8a8a8a",
	green = "#73c936",
	yellow = "#ffdd33",
	red = "#f43841",
	blue = "#96a6c8",
	purple = "#9e95c7",
	brown = "#cc8c3c",
}
local modes = {
	n = { "NORMAL", C.yellow },
	i = { "INSERT", C.green },
	v = { "VISUAL", C.blue },
	V = { "V-LINE", C.blue },
	["\22"] = { "V-BLOCK", C.purple },
	R = { "REPLACE", C.red },
	c = { "COMMAND", C.brown },
	t = { "TERMINAL", C.green },
	s = { "SELECT", C.blue },
	S = { "S-LINE", C.blue },
}
local visual_bg = { v = "#22304a", V = "#22304a", ["\22"] = "#30284a" }

local I = {
	vim = "\u{e62b}",
	branch = "\u{e0a0}",
	lambda = "λ",
	sepL = "\u{e0b0}",
	sepR = "\u{e0b2}",
	err = "\u{f057}",
	warn = "\u{f071}",
	info = "\u{f05a}",
	lsp = "\u{f085}",
	clock = "\u{f017}",
	lock = "\u{f023}",
	rec = "\u{f111}",
}
local spin_frames = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }

local function hl(name, opts)
	api.nvim_set_hl(0, name, opts)
end
local function esc(s)
	return (tostring(s):gsub("%%", "%%%%"))
end
local function mode()
	return api.nvim_get_mode().mode:sub(1, 1)
end
local function mcolor()
	return (modes[mode()] or modes.n)[2]
end

local function loop(ms, fn)
	local t = uv.new_timer()
	t:start(0, ms, vim.schedule_wrap(fn))
	return t
end
local function stop(t)
	if t then
		t:stop()
		t:close()
	end
end

---------------------------------------------------------------------------
-- Cursor: shape and color per mode
---------------------------------------------------------------------------
vim.opt.guicursor = {
	"n-c:block-nCursor",
	"i-ci-ve:ver25-iCursor",
	"v:block-vCursor",
	"r-cr-o:hor20-rCursor",
	"a:blinkwait700-blinkoff400-blinkon250",
}

---------------------------------------------------------------------------
-- Highlights
---------------------------------------------------------------------------
local function set_static()
	hl("nCursor", { fg = C.bar, bg = C.yellow })
	hl("iCursor", { fg = C.bar, bg = C.green })
	hl("vCursor", { fg = C.bar, bg = C.blue })
	hl("rCursor", { fg = C.bar, bg = C.red })

	hl("StatusLine", { fg = C.fg, bg = C.bar })
	hl("StatusLineNC", { fg = C.dim, bg = C.bar })
	hl("StlBar", { fg = C.fg, bg = C.bar })
	hl("StlSeg", { fg = C.fg, bg = C.seg, bold = true })
	hl("StlSegSep", { fg = C.seg, bg = C.bar })
	hl("StlBranch", { fg = C.green, bg = C.seg, bold = true })
	hl("StlDirty", { fg = C.yellow, bg = C.seg, bold = true })
	hl("StlLsp", { fg = C.blue, bg = C.seg, bold = true })
	hl("StlDir", { fg = C.dim, bg = C.bar })
	hl("StlFile", { fg = C.fg, bg = C.bar, bold = true })
	hl("StlMod", { fg = C.red, bg = C.bar, bold = true })
	hl("StlErr", { fg = C.red, bg = C.bar, bold = true })
	hl("StlWarn", { fg = C.yellow, bg = C.bar, bold = true })
	hl("StlInfo", { fg = C.blue, bg = C.bar })
	hl("StlSpin", { fg = C.green, bg = C.bar, bold = true })
	hl("StlRec", { fg = C.bar, bg = C.red, bold = true })
	hl("StlRecOff", { fg = C.red, bg = C.bar, bold = true })
	hl("CursorLine", { bg = "#1c1c1c" })
	hl("Comment", { fg = "#95a99f", italic = true })
	hl("LspInlayHint", { fg = "#6f8078", bg = "NONE", italic = true })
end

-- Redefining a highlight group makes Neovim redraw the whole screen, so only
-- do it when the mode's colour really changes (not on every n -> operator ->
-- n round trip that yy, dd, cw and friends make).
local painted
local function paint(force)
	local m = mode()
	local clo = (m == "i") and "both" or "number"
	if vim.wo.cursorlineopt ~= clo then
		vim.wo.cursorlineopt = clo
	end
	local key = (modes[m] and m or "n") .. (visual_bg[m] or "")
	if key == painted and not force then
		return
	end
	painted = key
	local c = mcolor()
	hl("StlMode", { fg = C.bar, bg = c, bold = true })
	hl("StlModeSep", { fg = c, bg = C.seg })
	hl("CursorLineNr", { fg = c, bold = true })
	hl("WinSeparator", { fg = c })
	hl("FloatBorder", { fg = c })
	local vb = visual_bg[m]
	if vb then
		hl("Visual", { bg = vb })
	end
	vim.cmd.redrawstatus()
end

---------------------------------------------------------------------------
-- Git: branch, ahead/behind, dirty count (fetched in the background)
---------------------------------------------------------------------------
local function git_refresh(buf)
	local root = vim.fs.root(buf, ".git")
	if not root then
		vim.b[buf].git = nil
		return
	end
	vim.system({ "git", "-C", root, "status", "--porcelain", "--branch" }, { text = true }, function(r)
		if r.code ~= 0 then
			return
		end
		local lines = vim.split(r.stdout or "", "\n", { trimempty = true })
		local head = (lines[1] or ""):sub(4):gsub("^No commits yet on ", ""):gsub("^Initial commit on ", "")
		local info = {
			branch = head:match("^(.-)%.%.%.") or head:match("^(%S+)") or "?",
			ahead = tonumber(head:match("ahead (%d+)")) or 0,
			behind = tonumber(head:match("behind (%d+)")) or 0,
			dirty = math.max(#lines - 1, 0),
		}
		vim.schedule(function()
			if api.nvim_buf_is_valid(buf) then
				vim.b[buf].git = info
				vim.cmd.redrawstatus()
			end
		end)
	end)
end

---------------------------------------------------------------------------
-- Live state: macro blink, LSP spinner
---------------------------------------------------------------------------
local blink = { on = true, timer = nil }
local spin = { i = 1, timer = nil, jobs = {} }

---------------------------------------------------------------------------
-- Statusline segments
---------------------------------------------------------------------------
-- The statusline is rebuilt on every redraw, so the path lookups are cached
-- per buffer and dropped when the file is renamed or the cwd changes.
local path_cache, cwd_tail = {}, nil

local function seg_git()
	local g = vim.b.git
	if not g then
		cwd_tail = cwd_tail or esc(vim.fn.fnamemodify(vim.fn.getcwd(), ":t"))
		return "%#StlSeg# " .. I.lambda .. " " .. cwd_tail .. " "
	end
	local s = "%#StlBranch# " .. I.branch .. " " .. esc(g.branch)
	if g.ahead > 0 then
		s = s .. " ↑" .. g.ahead
	end
	if g.behind > 0 then
		s = s .. " ↓" .. g.behind
	end
	if g.dirty > 0 then
		s = s .. "%#StlDirty# ~" .. g.dirty
	end
	return s .. " "
end

local function seg_rec()
	local r = vim.fn.reg_recording()
	if r == "" then
		return ""
	end
	return (blink.on and "%#StlRec#" or "%#StlRecOff#") .. " " .. I.rec .. " REC @" .. r .. " %#StlBar# "
end

local function seg_file()
	local name = api.nvim_buf_get_name(0)
	if name == "" then
		return "%#StlDir#[scratch]"
	end
	local buf = api.nvim_get_current_buf()
	local cached = path_cache[buf]
	if not cached or cached.name ~= name then
		local dir = vim.fn.fnamemodify(name, ":~:.:h")
		local tail = vim.fn.fnamemodify(name, ":t")
		local d = (dir == ".") and "" or (esc(dir) .. "/")
		cached = { name = name, str = "%#StlDir#" .. d .. "%#StlFile#" .. esc(tail) }
		path_cache[buf] = cached
	end
	local s = cached.str
	if vim.bo.modified then
		s = s .. " %#StlMod#●"
	end
	if vim.bo.readonly or not vim.bo.modifiable then
		s = s .. " %#StlMod#" .. I.lock
	end
	return s
end

local function seg_spinner()
	local _, title = next(spin.jobs)
	if not title then
		return ""
	end
	return "%#StlSpin#" .. spin_frames[spin.i] .. " " .. esc(title) .. "  "
end

local function seg_diag()
	local n, S = vim.diagnostic.count(0), vim.diagnostic.severity
	local s = ""
	if (n[S.ERROR] or 0) > 0 then
		s = s .. "%#StlErr#" .. I.err .. " " .. n[S.ERROR] .. " "
	end
	if (n[S.WARN] or 0) > 0 then
		s = s .. "%#StlWarn#" .. I.warn .. " " .. n[S.WARN] .. " "
	end
	if (n[S.INFO] or 0) > 0 then
		s = s .. "%#StlInfo#" .. I.info .. " " .. n[S.INFO] .. " "
	end
	return s
end

local function seg_lsp()
	local list = {}
	for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
		list[#list + 1] = c.name
	end
	if #list == 0 then
		return "%#StlSeg# " .. I.lsp .. " off "
	end
	return "%#StlLsp# " .. I.lsp .. " " .. table.concat(list, " ") .. " "
end

--  NORMAL  master ↑1 ~3  dir/file ●      ⠹ Indexing  ct   3  40  lua_ls  26:0  23:49
function _G.statusline()
	local m = modes[mode()] or { mode() }
	return table.concat({
		"%#StlMode# ",
		I.vim,
		" ",
		m[1],
		" ",
		"%#StlModeSep#",
		I.sepL,
		seg_git(),
		"%#StlSegSep#",
		I.sepL,
		"%#StlBar# ",
		seg_rec(),
		seg_file(),
		"%#StlBar#%=",
		seg_spinner(),
		"%#StlBar#%S  ",
		seg_diag(),
		"%#StlSegSep#",
		I.sepR,
		seg_lsp(),
		"%#StlModeSep#",
		I.sepR,
		"%#StlMode# %l:%c  ",
		I.clock,
		" ",
		os.date("%H:%M:%S"),
		" ",
	})
end
vim.opt.statusline = "%!v:lua.statusline()"
vim.opt.showcmdloc = "statusline"
vim.opt.showmode = false

---------------------------------------------------------------------------
-- Autocmds and timers
---------------------------------------------------------------------------
au("ColorScheme", {
	group = aug,
	callback = function()
		set_static()
		paint(true)
	end,
})
au({ "ModeChanged", "VimEnter", "WinEnter" }, {
	group = aug,
	callback = function()
		paint()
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

au({ "BufEnter", "BufWritePost", "FocusGained", "TermLeave", "ShellCmdPost" }, {
	group = aug,
	callback = function(a)
		git_refresh(a.buf)
	end,
})

au({ "DiagnosticChanged", "LspAttach", "LspDetach" }, {
	group = aug,
	callback = function()
		vim.cmd.redrawstatus()
	end,
})

au("RecordingEnter", {
	group = aug,
	callback = function()
		blink.timer = loop(500, function()
			blink.on = not blink.on
			vim.cmd.redrawstatus()
		end)
	end,
})
au("RecordingLeave", {
	group = aug,
	callback = function()
		stop(blink.timer)
		blink.timer, blink.on = nil, true
		vim.schedule(function()
			vim.cmd.redrawstatus()
		end)
	end,
})

au("LspProgress", {
	group = aug,
	callback = function(a)
		local p = a.data.params
		local v = p.value or {}
		local key = a.data.client_id .. ":" .. tostring(p.token)
		if v.kind == "end" then
			spin.jobs[key] = nil
		else
			spin.jobs[key] = v.title or v.message or "working"
		end
		if next(spin.jobs) and not spin.timer then
			spin.timer = loop(80, function()
				spin.i = spin.i % #spin_frames + 1
				vim.cmd.redrawstatus()
			end)
		elseif not next(spin.jobs) and spin.timer then
			stop(spin.timer)
			spin.timer = nil
			vim.cmd.redrawstatus()
		end
	end,
})

loop(1000, function()
	vim.cmd.redrawstatus()
end) -- keep the clock fresh

set_static()
paint(true)
