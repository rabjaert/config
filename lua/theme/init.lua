-- Turns a palette from lua/theme/palettes.lua into a complete colorscheme:
-- editor, syntax, tree-sitter, LSP, diagnostics and the plugins used here.
--
--   :colorscheme ember | lagoon | cracked | fleury
--   require("theme").cycle()        next theme           (<space>n)
--   require("theme").toggle_glass() see-through editor   (<space>z)
--
-- The choice is saved in theme.json in this config folder. That file is in
-- git, so commit it and every machine that pulls the config looks the same.
local palettes = require("theme.palettes")
local M = {}

local state_file = vim.fn.stdpath("config") .. "/theme.json"

---Mix two "#rrggbb" colours; `t` is how much of `a` to keep (0..1).
function M.mix(a, b, t)
	local function rgb(c)
		return tonumber(c:sub(2, 3), 16), tonumber(c:sub(4, 5), 16), tonumber(c:sub(6, 7), 16)
	end
	local r1, g1, b1 = rgb(a)
	local r2, g2, b2 = rgb(b)
	local function ch(x, y)
		return math.floor(x * t + y * (1 - t) + 0.5)
	end
	return string.format("#%02x%02x%02x", ch(r1, r2), ch(g1, g2), ch(b1, b2))
end

---The palette in use (ember until a theme has been loaded).
function M.palette()
	return M.current or palettes.ember
end

local function groups(p, glass)
	local mix = M.mix
	local none = "NONE"
	local bg = glass and none or p.bg
	local tint = function(c, t)
		return mix(c, p.bg, t)
	end

	return {
		-- Editor ------------------------------------------------------------
		Normal = { fg = p.fg, bg = bg },
		NormalNC = { fg = p.fg, bg = bg },
		NormalFloat = { fg = p.fg, bg = glass and none or p.bg },
		FloatBorder = { fg = p.line, bg = glass and none or p.bg },
		FloatTitle = { fg = p.accent, bg = glass and none or p.bg, bold = true },
		FloatFooter = { fg = p.comment, bg = glass and none or p.bg },
		Cursor = { fg = p.bg0, bg = p.mode.n },
		lCursor = { link = "Cursor" },
		TermCursor = { link = "Cursor" },
		nCursor = { fg = p.bg0, bg = p.mode.n },
		iCursor = { fg = p.bg0, bg = p.mode.i },
		vCursor = { fg = p.bg0, bg = p.mode.v },
		rCursor = { fg = p.bg0, bg = p.mode.r },
		CursorLine = { bg = glass and none or p.bg1 },
		CursorColumn = { bg = p.bg1 },
		ColorColumn = { bg = glass and none or tint(p.bg1, 0.6) },
		CursorLineNr = { fg = p.accent, bold = true },
		LineNr = { fg = p.mute },
		SignColumn = { fg = p.mute, bg = bg },
		FoldColumn = { fg = p.mute, bg = bg },
		Folded = { fg = p.comment, bg = p.bg1, italic = true },
		Visual = { bg = p.bg3 },
		VisualNOS = { bg = p.bg3 },
		Search = { fg = p.bg0, bg = p.yellow },
		IncSearch = { fg = p.bg0, bg = p.accent, bold = true },
		CurSearch = { fg = p.bg0, bg = p.accent, bold = true },
		Substitute = { fg = p.bg0, bg = p.red },
		MatchParen = { fg = p.bright, bg = p.bg3, bold = true },
		Pmenu = { fg = p.fg, bg = p.bg1 },
		PmenuSel = { fg = p.bright, bg = p.bg3, bold = true },
		PmenuSbar = { bg = p.bg1 },
		PmenuThumb = { bg = p.line },
		PmenuKind = { fg = p.type, bg = p.bg1 },
		PmenuExtra = { fg = p.comment, bg = p.bg1 },
		PmenuMatch = { fg = p.accent2, bg = p.bg1, bold = true },
		PmenuMatchSel = { fg = p.accent2, bg = p.bg3, bold = true },
		WildMenu = { fg = p.bg0, bg = p.accent2 },
		StatusLine = { fg = p.fg, bg = glass and none or p.bg0 },
		StatusLineNC = { fg = p.comment, bg = glass and none or p.bg0 },
		WinSeparator = { fg = p.line },
		VertSplit = { fg = p.line },
		WinBar = { fg = p.dim, bg = bg },
		WinBarNC = { fg = p.comment, bg = bg },
		TabLine = { fg = p.comment, bg = glass and none or p.bg0 },
		TabLineSel = { fg = p.bright, bg = p.bg2, bold = true },
		TabLineFill = { bg = glass and none or p.bg0 },
		NonText = { fg = p.mute },
		Whitespace = { fg = p.guide },
		SpecialKey = { fg = p.mute },
		EndOfBuffer = { fg = bg == none and p.bg0 or p.bg },
		Conceal = { fg = p.mute },
		Directory = { fg = p.type },
		Title = { fg = p.accent2, bold = true },
		ErrorMsg = { fg = p.red, bold = true },
		WarningMsg = { fg = p.yellow },
		MoreMsg = { fg = p.accent2 },
		ModeMsg = { fg = p.fg, bold = true },
		Question = { fg = p.accent2 },
		MsgArea = { fg = p.fg },
		MsgSeparator = { fg = p.line },
		QuickFixLine = { bg = p.bg3, bold = true },
		qfLineNr = { fg = p.constant },
		qfFileName = { fg = p.type },
		SpellBad = { undercurl = true, sp = p.red },
		SpellCap = { undercurl = true, sp = p.yellow },
		SpellRare = { undercurl = true, sp = p.purple },
		SpellLocal = { undercurl = true, sp = p.teal },

		-- Diff --------------------------------------------------------------
		DiffAdd = { bg = tint(p.green, 0.18) },
		DiffChange = { bg = tint(p.blue, 0.14) },
		DiffDelete = { fg = tint(p.red, 0.6), bg = tint(p.red, 0.16) },
		DiffText = { bg = tint(p.blue, 0.32) },
		Added = { fg = p.green },
		Changed = { fg = p.blue },
		Removed = { fg = p.red },
		diffAdded = { fg = p.green },
		diffRemoved = { fg = p.red },
		diffChanged = { fg = p.blue },
		diffFile = { fg = p.accent2, bold = true },
		diffLine = { fg = p.purple },

		-- Syntax ------------------------------------------------------------
		Comment = { fg = p.comment, italic = true },
		Constant = { fg = p.constant },
		String = { fg = p.string },
		Character = { fg = p.string },
		Number = { fg = p.constant },
		Boolean = { fg = p.constant },
		Float = { fg = p.constant },
		Identifier = { fg = p.fg },
		Function = { fg = p.func, bold = true },
		Statement = { fg = p.keyword },
		Conditional = { fg = p.keyword },
		Repeat = { fg = p.keyword },
		Label = { fg = p.keyword },
		Operator = { fg = p.dim },
		Keyword = { fg = p.keyword },
		Exception = { fg = p.keyword },
		PreProc = { fg = p.module },
		Include = { fg = p.keyword },
		Define = { fg = p.keyword },
		Macro = { fg = p.special },
		PreCondit = { fg = p.module },
		Type = { fg = p.type },
		StorageClass = { fg = p.keyword },
		Structure = { fg = p.type },
		Typedef = { fg = p.type },
		Special = { fg = p.special },
		SpecialChar = { fg = p.special },
		Tag = { fg = p.keyword },
		Delimiter = { fg = p.dim },
		SpecialComment = { fg = p.dim, italic = true },
		Debug = { fg = p.red },
		Underlined = { fg = p.blue, underline = true },
		Ignore = { fg = p.mute },
		Error = { fg = p.red },
		Todo = { fg = p.bg0, bg = p.yellow, bold = true },

		-- Tree-sitter -------------------------------------------------------
		["@variable"] = { fg = p.fg },
		["@variable.builtin"] = { fg = p.module, italic = true },
		["@variable.parameter"] = { fg = p.param },
		["@variable.member"] = { fg = p.field },
		["@property"] = { fg = p.field },
		["@constant"] = { fg = p.constant },
		["@constant.builtin"] = { fg = p.constant, italic = true },
		["@constant.macro"] = { fg = p.special },
		["@module"] = { fg = p.module },
		["@module.builtin"] = { fg = p.module, italic = true },
		["@label"] = { fg = p.keyword },
		["@string"] = { fg = p.string },
		["@string.escape"] = { fg = p.special, bold = true },
		["@string.regexp"] = { fg = p.special },
		["@string.special"] = { fg = p.special },
		["@string.special.url"] = { fg = p.blue, underline = true },
		["@character"] = { fg = p.string },
		["@number"] = { fg = p.constant },
		["@boolean"] = { fg = p.constant },
		["@type"] = { fg = p.type },
		["@type.builtin"] = { fg = p.type, italic = true },
		["@type.definition"] = { fg = p.type },
		["@attribute"] = { fg = p.special },
		["@function"] = { fg = p.func, bold = true },
		["@function.builtin"] = { fg = p.func },
		["@function.call"] = { fg = p.func },
		["@function.macro"] = { fg = p.special },
		["@function.method"] = { fg = p.func, bold = true },
		["@function.method.call"] = { fg = p.func },
		["@constructor"] = { fg = p.type },
		["@operator"] = { fg = p.dim },
		["@keyword"] = { fg = p.keyword },
		["@keyword.function"] = { fg = p.keyword },
		["@keyword.operator"] = { fg = p.keyword },
		["@keyword.return"] = { fg = p.keyword, bold = true },
		["@keyword.import"] = { fg = p.keyword },
		["@keyword.modifier"] = { fg = p.keyword },
		["@keyword.exception"] = { fg = p.keyword },
		["@punctuation.delimiter"] = { fg = p.dim },
		["@punctuation.bracket"] = { fg = p.dim },
		["@punctuation.special"] = { fg = p.special },
		["@comment"] = { link = "Comment" },
		["@comment.documentation"] = { fg = mix(p.comment, p.fg, 0.75), italic = true },
		["@comment.todo"] = { fg = p.bg0, bg = p.yellow, bold = true },
		["@comment.note"] = { fg = p.bg0, bg = p.blue, bold = true },
		["@comment.warning"] = { fg = p.bg0, bg = p.orange, bold = true },
		["@comment.error"] = { fg = p.bg0, bg = p.red, bold = true },
		["@tag"] = { fg = p.keyword },
		["@tag.builtin"] = { fg = p.keyword },
		["@tag.attribute"] = { fg = p.func },
		["@tag.delimiter"] = { fg = p.dim },
		["@markup.heading"] = { fg = p.accent2, bold = true },
		["@markup.heading.1"] = { fg = p.accent, bold = true },
		["@markup.heading.2"] = { fg = p.accent2, bold = true },
		["@markup.heading.3"] = { fg = p.yellow, bold = true },
		["@markup.heading.4"] = { fg = p.green, bold = true },
		["@markup.heading.5"] = { fg = p.purple, bold = true },
		["@markup.heading.6"] = { fg = p.dim, bold = true },
		["@markup.strong"] = { fg = p.bright, bold = true },
		["@markup.italic"] = { italic = true },
		["@markup.strikethrough"] = { strikethrough = true },
		["@markup.underline"] = { underline = true },
		["@markup.link"] = { fg = p.blue },
		["@markup.link.label"] = { fg = p.accent2 },
		["@markup.link.url"] = { fg = p.blue, underline = true },
		["@markup.raw"] = { fg = p.string },
		["@markup.list"] = { fg = p.accent },
		["@markup.list.checked"] = { fg = p.green },
		["@markup.list.unchecked"] = { fg = p.dim },
		["@markup.quote"] = { fg = p.comment, italic = true },
		["@diff.plus"] = { fg = p.green },
		["@diff.minus"] = { fg = p.red },
		["@diff.delta"] = { fg = p.blue },

		-- LSP ---------------------------------------------------------------
		["@lsp.type.namespace"] = { link = "@module" },
		["@lsp.type.parameter"] = { link = "@variable.parameter" },
		["@lsp.type.property"] = { link = "@property" },
		["@lsp.type.enumMember"] = { link = "@constant" },
		["@lsp.type.macro"] = { link = "@function.macro" },
		["@lsp.type.decorator"] = { link = "@attribute" },
		["@lsp.type.selfKeyword"] = { link = "@variable.builtin" },
		["@lsp.type.lifetime"] = { fg = p.purple, italic = true },
		["@lsp.type.variable"] = {}, -- let tree-sitter decide
		["@lsp.typemod.variable.constant"] = { link = "@constant" },
		["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
		["@lsp.mod.deprecated"] = { strikethrough = true },
		LspReferenceText = { bg = p.bg2 },
		LspReferenceRead = { bg = p.bg2 },
		LspReferenceWrite = { bg = p.bg2, underline = true },
		LspInlayHint = { fg = mix(p.comment, p.bg, 0.75), italic = true },
		LspCodeLens = { fg = p.comment },
		LspSignatureActiveParameter = { fg = p.yellow, bold = true, underline = true },

		-- Diagnostics -------------------------------------------------------
		DiagnosticError = { fg = p.red },
		DiagnosticWarn = { fg = p.yellow },
		DiagnosticInfo = { fg = p.blue },
		DiagnosticHint = { fg = p.teal },
		DiagnosticOk = { fg = p.green },
		DiagnosticVirtualTextError = { fg = p.red, bg = tint(p.red, 0.1) },
		DiagnosticVirtualTextWarn = { fg = p.yellow, bg = tint(p.yellow, 0.1) },
		DiagnosticVirtualTextInfo = { fg = p.blue, bg = tint(p.blue, 0.1) },
		DiagnosticVirtualTextHint = { fg = p.teal, bg = tint(p.teal, 0.1) },
		DiagnosticUnderlineError = { undercurl = true, sp = p.red },
		DiagnosticUnderlineWarn = { undercurl = true, sp = p.yellow },
		DiagnosticUnderlineInfo = { undercurl = true, sp = p.blue },
		DiagnosticUnderlineHint = { undercurl = true, sp = p.teal },
		DiagnosticUnnecessary = { fg = p.comment },
		DiagnosticDeprecated = { strikethrough = true, sp = p.comment },

		-- blink.cmp ---------------------------------------------------------
		BlinkCmpMenu = { link = "Pmenu" },
		BlinkCmpMenuBorder = { fg = p.line, bg = p.bg1 },
		BlinkCmpMenuSelection = { link = "PmenuSel" },
		BlinkCmpScrollBarThumb = { bg = p.line },
		BlinkCmpScrollBarGutter = { bg = p.bg1 },
		BlinkCmpLabel = { fg = p.fg },
		BlinkCmpLabelMatch = { fg = p.accent2, bold = true },
		BlinkCmpLabelDeprecated = { fg = p.comment, strikethrough = true },
		BlinkCmpLabelDetail = { fg = p.comment },
		BlinkCmpLabelDescription = { fg = p.comment },
		BlinkCmpSource = { fg = p.mute },
		BlinkCmpGhostText = { fg = p.mute, italic = true },
		BlinkCmpDoc = { fg = p.fg, bg = p.bg1 },
		BlinkCmpDocBorder = { fg = p.line, bg = p.bg1 },
		BlinkCmpDocSeparator = { fg = p.line, bg = p.bg1 },
		BlinkCmpSignatureHelp = { fg = p.fg, bg = p.bg1 },
		BlinkCmpSignatureHelpBorder = { fg = p.line, bg = p.bg1 },
		BlinkCmpSignatureHelpActiveParameter = { link = "LspSignatureActiveParameter" },
		BlinkCmpKind = { fg = p.type },
		BlinkCmpKindFunction = { fg = p.func },
		BlinkCmpKindMethod = { fg = p.func },
		BlinkCmpKindConstructor = { fg = p.type },
		BlinkCmpKindVariable = { fg = p.fg },
		BlinkCmpKindField = { fg = p.field },
		BlinkCmpKindProperty = { fg = p.field },
		BlinkCmpKindKeyword = { fg = p.keyword },
		BlinkCmpKindSnippet = { fg = p.green },
		BlinkCmpKindText = { fg = p.dim },
		BlinkCmpKindConstant = { fg = p.constant },
		BlinkCmpKindEnum = { fg = p.type },
		BlinkCmpKindEnumMember = { fg = p.constant },
		BlinkCmpKindModule = { fg = p.module },
		BlinkCmpKindStruct = { fg = p.type },
		BlinkCmpKindClass = { fg = p.type },
		BlinkCmpKindInterface = { fg = p.type },
		BlinkCmpKindFile = { fg = p.field },
		BlinkCmpKindFolder = { fg = p.type },

		-- fzf-lua (with fzf_colors = true the fzf side follows these too) ------
		FzfLuaNormal = { fg = p.fg, bg = glass and none or p.bg },
		FzfLuaBorder = { fg = p.line, bg = glass and none or p.bg },
		FzfLuaTitle = { fg = p.bg0, bg = p.accent, bold = true },
		FzfLuaPreviewNormal = { fg = p.fg, bg = glass and none or p.bg },
		FzfLuaPreviewBorder = { fg = p.line, bg = glass and none or p.bg },
		FzfLuaPreviewTitle = { fg = p.bg0, bg = p.accent2, bold = true },
		FzfLuaCursorLine = { bg = p.bg2 },
		FzfLuaHeaderBind = { fg = p.yellow },
		FzfLuaHeaderText = { fg = p.string },
		FzfLuaPathLineNr = { fg = p.green },
		FzfLuaPathColNr = { fg = p.blue },
		FzfLuaBufNr = { fg = p.yellow },
		FzfLuaBufFlagCur = { fg = p.accent },
		FzfLuaBufFlagAlt = { fg = p.blue },
		FzfLuaTabTitle = { fg = p.accent2, bold = true },
		FzfLuaTabMarker = { fg = p.yellow, bold = true },
		FzfLuaLiveSym = { fg = p.accent },
		FzfLuaDirPart = { fg = p.comment },
		FzfLuaFilePart = { fg = p.bright },
		FzfLuaFzfNormal = { fg = p.fg },
		FzfLuaFzfCursorLine = { fg = p.bright, bg = p.bg2 },
		FzfLuaFzfMatch = { fg = p.accent2, bold = true },
		FzfLuaFzfBorder = { fg = p.line },
		FzfLuaFzfScrollbar = { fg = p.line },
		FzfLuaFzfSeparator = { fg = p.line },
		FzfLuaFzfGutter = { bg = glass and none or p.bg },
		FzfLuaFzfHeader = { fg = p.comment },
		FzfLuaFzfInfo = { fg = p.comment },
		FzfLuaFzfPointer = { fg = p.accent },
		FzfLuaFzfMarker = { fg = p.green },
		FzfLuaFzfSpinner = { fg = p.accent2 },
		FzfLuaFzfPrompt = { fg = p.accent, bold = true },
		FzfLuaFzfQuery = { fg = p.bright },

		-- which-key ---------------------------------------------------------
		WhichKey = { fg = p.accent2, bold = true },
		WhichKeyGroup = { fg = p.accent },
		WhichKeyDesc = { fg = p.fg },
		WhichKeySeparator = { fg = p.mute },
		WhichKeyValue = { fg = p.comment },
		WhichKeyNormal = { fg = p.fg, bg = glass and none or p.bg0 },
		WhichKeyBorder = { fg = p.line, bg = glass and none or p.bg0 },
		WhichKeyTitle = { fg = p.accent, bg = glass and none or p.bg0, bold = true },

		-- Oil ---------------------------------------------------------------
		OilDir = { fg = p.type, bold = true },
		OilDirIcon = { fg = p.type },
		OilDirHidden = { fg = mix(p.type, p.bg, 0.6) },
		OilFile = { fg = p.fg },
		OilFileHidden = { fg = p.comment },
		OilLink = { fg = p.accent2 },
		OilLinkTarget = { fg = p.comment },
		OilSocket = { fg = p.purple },
		OilCreate = { fg = p.green },
		OilDelete = { fg = p.red },
		OilMove = { fg = p.yellow },
		OilCopy = { fg = p.blue },
		OilChange = { fg = p.yellow },
		OilPurge = { fg = p.red },
		OilTrash = { fg = p.red },
		OilRestore = { fg = p.green },

		-- compile-mode ------------------------------------------------------
		CompileModeError = { fg = p.red, bold = true },
		CompileModeWarning = { fg = p.yellow },
		CompileModeInfo = { fg = p.green },
		CompileModeMessage = { underline = true },
		CompileModeMessageRow = { fg = p.constant },
		CompileModeMessageCol = { fg = p.blue },
		CompileModeCommandOutput = { fg = p.accent2 },
		CompileModeDirectoryMessage = { fg = p.comment },
		CompileModeOutputFile = { fg = p.type },
		CompileModeCheckResult = { fg = p.accent, bold = true },
		CompileModeCheckTarget = { fg = p.purple },
		CompileModeErrorLocus = { bg = p.bg3 },

		-- Neogit / diffview -------------------------------------------------
		NeogitBranch = { fg = p.accent2, bold = true },
		NeogitRemote = { fg = p.green, bold = true },
		NeogitSectionHeader = { fg = p.accent, bold = true },
		NeogitHunkHeader = { fg = p.dim, bg = p.bg1 },
		NeogitHunkHeaderHighlight = { fg = p.bright, bg = p.bg3, bold = true },
		NeogitHunkHeaderCursor = { fg = p.bright, bg = p.bg3, bold = true },
		NeogitDiffContext = { fg = p.dim, bg = glass and none or p.bg },
		NeogitDiffContextHighlight = { fg = p.fg, bg = p.bg1 },
		NeogitDiffContextCursor = { fg = p.fg, bg = p.bg1 },
		NeogitDiffAdd = { fg = p.green, bg = tint(p.green, 0.1) },
		NeogitDiffAddHighlight = { fg = p.green, bg = tint(p.green, 0.18) },
		NeogitDiffAddCursor = { fg = p.green, bg = tint(p.green, 0.18) },
		NeogitDiffDelete = { fg = p.red, bg = tint(p.red, 0.1) },
		NeogitDiffDeleteHighlight = { fg = p.red, bg = tint(p.red, 0.18) },
		NeogitDiffDeleteCursor = { fg = p.red, bg = tint(p.red, 0.18) },
		NeogitChangeModified = { fg = p.blue, bold = true },
		NeogitChangeAdded = { fg = p.green, bold = true },
		NeogitChangeDeleted = { fg = p.red, bold = true },
		NeogitChangeRenamed = { fg = p.purple, bold = true },
		NeogitUntrackedfiles = { fg = p.orange, bold = true },
		DiffviewFilePanelTitle = { fg = p.accent, bold = true },
		DiffviewFilePanelCounter = { fg = p.accent2 },

		-- Lazy / Mason ------------------------------------------------------
		LazyNormal = { fg = p.fg, bg = glass and none or p.bg },
		LazyH1 = { fg = p.bg0, bg = p.accent, bold = true },
		LazyButton = { fg = p.fg, bg = p.bg2 },
		LazyButtonActive = { fg = p.bg0, bg = p.accent2, bold = true },
		LazySpecial = { fg = p.accent2 },
		LazyProgressDone = { fg = p.accent },
		LazyProgressTodo = { fg = p.line },
		MasonNormal = { fg = p.fg, bg = glass and none or p.bg },
		MasonHeader = { fg = p.bg0, bg = p.accent, bold = true },
		MasonHighlight = { fg = p.accent2 },
		MasonHighlightBlock = { fg = p.bg0, bg = p.accent2 },
		MasonHighlightBlockBold = { fg = p.bg0, bg = p.accent2, bold = true },
		MasonMuted = { fg = p.comment },
		MasonMutedBlock = { fg = p.fg, bg = p.bg2 },
		MasonMutedBlockBold = { fg = p.fg, bg = p.bg2, bold = true },

		-- mini.indentscope: the indent line of the block the cursor is in
		MiniIndentscopeSymbol = { fg = p.comment },

		-- flash: the jump labels, and the rest of the screen dimmed
		FlashLabel = { fg = "#ffffff", bg = p.red, bold = true },
		FlashMatch = { fg = p.accent, underline = true },
		FlashCurrent = { fg = p.accent, bold = true, underline = true },
		FlashBackdrop = { fg = p.mute },

		-- gitsigns ----------------------------------------------------------
		GitSignsAdd = { fg = p.green },
		GitSignsChange = { fg = p.yellow },
		GitSignsDelete = { fg = p.red },

		-- Harpoon / undotree / misc -----------------------------------------
		HarpoonWindow = { link = "NormalFloat" },
		HarpoonBorder = { link = "FloatBorder" },
		UndotreeNodeCurrent = { fg = p.accent, bold = true },
		UndotreeSavedBig = { fg = p.green, bold = true },
		healthSuccess = { fg = p.green },
		healthWarning = { fg = p.yellow },
		healthError = { fg = p.red },
	}
end

local function terminal(p)
	local c = {
		p.bg2, p.red, p.green, p.yellow, p.blue, p.purple, p.teal, p.fg,
		p.mute, p.red, p.green, p.yellow, p.blue, p.purple, p.teal, p.bright,
	}
	for i, v in ipairs(c) do
		vim.g["terminal_color_" .. (i - 1)] = v
	end
end

-- Give the terminal the theme's background as its own (the OSC 11 escape
-- code). The see-through editor and the window padding then get the theme's
-- tint, with whatever opacity and blur the terminal adds, on any machine,
-- without touching the terminal's config. Reset when Neovim exits.
-- Turn off with `vim.g.theme_terminal_bg = false` in lua/config/options.lua.
local function terminal_bg(color)
	if vim.g.theme_terminal_bg == false or not vim.api.nvim_ui_send then
		return
	end
	pcall(vim.api.nvim_ui_send, color and ("\27]11;%s\27\\"):format(color) or "\27]111\27\\")
end

local function read_state()
	local f = io.open(state_file, "r")
	if not f then
		return {}
	end
	local ok, data = pcall(vim.json.decode, f:read("*a"))
	f:close()
	return (ok and type(data) == "table") and data or {}
end

local function save_state()
	local f = io.open(state_file, "w")
	if f then
		f:write(('{ "name": "%s", "glass": %s }\n'):format(vim.g.colors_name, tostring(vim.g.theme_glass or false)))
		f:close()
	end
end

---Apply a palette. Called by the files in colors/.
function M.load(name)
	local p = palettes[name]
	if not p then
		vim.notify("theme: unknown palette " .. tostring(name), vim.log.levels.ERROR)
		return
	end
	vim.cmd("highlight clear")
	vim.o.background = "dark"
	vim.o.termguicolors = true
	vim.g.colors_name = name
	M.current = p
	for group, opts in pairs(groups(p, vim.g.theme_glass)) do
		vim.api.nvim_set_hl(0, group, opts)
	end
	-- a palette can restyle single groups on top of the shared rules
	for group, opts in pairs(p.hl or {}) do
		vim.api.nvim_set_hl(0, group, opts)
	end
	-- the whole cursor line lit up, or only its number: the palette decides
	vim.o.cursorlineopt = p.cursorline and "both" or "number"
	terminal_bg(p.bg)
	terminal(p)
end

---Load the theme from theme.json (or the default) at startup.
function M.setup(default)
	local saved = read_state()
	vim.g.theme_glass = saved.glass == true
	local name = palettes[saved.name] and saved.name or default
	if not pcall(vim.cmd.colorscheme, name) then
		vim.cmd.colorscheme(default)
	end

	local group = vim.api.nvim_create_augroup("theme_terminal_bg", { clear = true })
	-- at startup the terminal is not attached yet when the theme loads
	vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, {
		group = group,
		callback = function()
			terminal_bg(M.current and M.current.bg)
		end,
	})
	vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
		group = group,
		callback = function()
			terminal_bg(nil)
		end,
	})
end

---Switch to the next hand-built theme and remember it.
function M.cycle()
	local order, idx = palettes.order, 0
	for i, name in ipairs(order) do
		if name == vim.g.colors_name then
			idx = i
		end
	end
	local name = order[idx % #order + 1]
	vim.cmd.colorscheme(name)
	save_state()
	vim.notify("Theme: " .. name)
end

---Toggle a see-through editor background, so the terminal's own background
---(opacity, blur or an image) shows through.
function M.toggle_glass()
	vim.g.theme_glass = not vim.g.theme_glass
	vim.cmd.colorscheme(vim.g.colors_name)
	save_state()
	vim.notify("See-through background: " .. (vim.g.theme_glass and "on" or "off"))
end

return M
