-- Colour palettes for the hand-built themes. Every palette fills the same
-- slots, so lua/theme/init.lua can turn any of them into a full colorscheme
-- and lua/config/ui.lua can colour the statusline from it.
--
-- To make your own: copy one, change the colours, add its name to `order`
-- and a three-line file in colors/.
local M = {}

M.order = { "ember", "lagoon", "cracked", "fleury" }

-- Deep navy with warm orange and cool blue.
M.ember = {
	bg0 = "#040a14", -- statusline, darkest
	bg = "#06101e", -- editor
	bg1 = "#0a1829", -- cursor line
	bg2 = "#0f2238", -- popup menus, statusline segments
	bg3 = "#17324f", -- selection
	line = "#1c3a5e", -- borders
	guide = "#12243a", -- indent guides
	mute = "#35506d", -- line numbers
	comment = "#5a7a9c",
	dim = "#8ca3b8", -- punctuation, secondary text
	fg = "#e0d9c7", -- cream
	bright = "#f6f1e4",

	keyword = "#fd5e3a",
	string = "#fa8e6b",
	constant = "#f2c572",
	type = "#35b5ff",
	func = "#66def9",
	field = "#a9d6ee",
	module = "#35b5ff",
	param = "#e8cfa9",
	special = "#f2c572",

	red = "#ff4f6d",
	yellow = "#f2c572",
	green = "#7ddc9c",
	blue = "#35b5ff",
	teal = "#5ccfc0",
	purple = "#b9a0f7",
	orange = "#fd8a4b",

	accent = "#fd5e3a",
	accent2 = "#66def9",
	banner = { "#ff4f3a", "#f2c572" }, -- home screen title, top to bottom
	mode = { n = "#66def9", i = "#7ddc9c", v = "#b9a0f7", r = "#ff4f6d", c = "#f2c572", t = "#fd8a4b" },
}

-- Lagoon: the colours of craftzdog's solarized-osaka.nvim (default style),
-- taken from that theme's source. Keywords are green italic, strings and
-- constants cyan, functions and properties blue, types yellow, brackets and
-- builtins orange, imports and macros red, plain text a soft grey.
M.lagoon = {
	bg0 = "#000d11",
	bg = "#001419", -- base04
	bg1 = "#002c38", -- base03
	bg2 = "#063540", -- base02
	bg3 = "#0d4a5a",
	line = "#063540",
	guide = "#04252d",
	mute = "#3b5560",
	comment = "#576d74", -- base01
	dim = "#839395",
	fg = "#9eabac", -- base0
	bright = "#ede7d3", -- base2

	keyword = "#849900",
	string = "#29a298",
	constant = "#29a298",
	type = "#b28500",
	func = "#268bd3",
	field = "#268bd3",
	module = "#db302d",
	param = "#c94c16",
	special = "#c94c16",

	red = "#db302d",
	yellow = "#b28500",
	green = "#849900",
	blue = "#268bd3",
	teal = "#29a298",
	purple = "#6d71c4",
	orange = "#c94c16",

	accent = "#b28500",
	accent2 = "#29a298",
	banner = { "#29a298", "#268bd3" },
	mode = { n = "#268bd3", i = "#849900", v = "#d23681", r = "#db302d", c = "#b28500", t = "#29a298" },
	tab_italic = true, -- the open file's name in bold italic
	cursorline = true, -- light up the whole cursor line, not only its number
	-- Statusline: a teal bar, the branch and position blocks in the editor's
	-- own colour, and light arrows between them.
	stl = { bar = "#002c38", seg = "#001419", sep = "#adb8b8" },

	-- Single groups where solarized-osaka differs from the shared rules in
	-- lua/theme/init.lua. Applied last, on top of everything else.
	hl = {
		-- editor
		CursorLine = { bg = "#002c38" },
		LineNr = { fg = "#664c00" },
		CursorLineNr = { fg = "#c94c16" },
		Visual = { bg = "#063540" },
		Search = { fg = "#001419", bg = "#b28500" },
		IncSearch = { fg = "#ede7d3", bg = "#c94c16" },
		CurSearch = { fg = "#ede7d3", bg = "#c94c16" },
		MatchParen = { fg = "#ff9a99", bg = "#db302d", bold = true },
		Title = { fg = "#c94c16", bold = true },
		WinSeparator = { fg = "#063540", bold = true },
		FloatBorder = { fg = "#664c00" },
		FloatTitle = { fg = "#ede7d3" },
		Pmenu = { fg = "#9eabac", bg = "#063540" },
		PmenuSel = { fg = "#ede7d3", bg = "#576d74" },
		PmenuKind = { fg = "#9eabac", bg = "#063540" },
		PmenuExtra = { fg = "#576d74", bg = "#063540" },
		PmenuSbar = { bg = "#063540" },
		PmenuThumb = { bg = "#9eabac" },
		PmenuMatch = { fg = "#ede7d3", bg = "#063540", bold = true },
		PmenuMatchSel = { fg = "#fcf5e2", bg = "#576d74", bold = true },
		BlinkCmpMenuBorder = { fg = "#063540", bg = "#063540" },
		BlinkCmpScrollBarGutter = { bg = "#063540" },
		BlinkCmpScrollBarThumb = { bg = "#9eabac" },
		BlinkCmpLabel = { fg = "#9eabac" },
		BlinkCmpLabelMatch = { fg = "#268bd3" },
		BlinkCmpKind = { fg = "#c94c16" },
		BlinkCmpKindText = { fg = "#c94c16" },
		DiffAdd = { bg = "#103a3c" },
		DiffChange = { bg = "#3c1403" },
		DiffDelete = { bg = "#380605" },
		DiffText = { bg = "#154e50", bold = true },

		-- syntax
		Identifier = { fg = "#268bd3" },
		Function = { fg = "#268bd3" },
		Keyword = { fg = "#849900", italic = true },
		Operator = { fg = "#849900" },
		PreProc = { fg = "#db302d" },
		Include = { fg = "#db302d" },
		Define = { fg = "#db302d" },
		Macro = { fg = "#db302d" },
		PreCondit = { fg = "#db302d" },
		StorageClass = { fg = "#b28500" },
		Delimiter = { fg = "#c94c16" },
		Tag = { fg = "#c94c16" },
		Debug = { fg = "#c94c16" },

		-- tree-sitter
		["@variable.builtin"] = { fg = "#c94c16" },
		["@variable.member"] = { fg = "#29a298" },
		["@constant.builtin"] = { fg = "#c94c16" },
		["@constant.macro"] = { fg = "#db302d" },
		["@module.builtin"] = { fg = "#c94c16" },
		["@string.escape"] = { fg = "#a13c10" },
		["@string.regexp"] = { fg = "#2aeddd" },
		["@type.builtin"] = { fg = "#b28500" },
		["@attribute"] = { fg = "#db302d" },
		["@function"] = { fg = "#268bd3" },
		["@function.builtin"] = { fg = "#c94c16" },
		["@function.macro"] = { fg = "#db302d" },
		["@function.method"] = { fg = "#268bd3" },
		["@constructor"] = { fg = "#c94c16" },
		["@operator"] = { fg = "#849900" },
		["@keyword"] = { fg = "#849900", italic = true },
		["@keyword.return"] = { fg = "#849900", italic = true },
		["@keyword.modifier"] = { fg = "#849900", italic = true },
		["@keyword.import"] = { fg = "#db302d" },
		["@punctuation.delimiter"] = { fg = "#849900" },
		["@punctuation.bracket"] = { fg = "#c94c16" },
		["@tag.attribute"] = { fg = "#268bd3" },
		["@tag.delimiter"] = { fg = "#c94c16" },

		-- language server
		["@lsp.type.interface"] = { fg = "#268bd3" },
		["@lsp.type.builtinType"] = { fg = "#b28500" },
		["@lsp.type.lifetime"] = { fg = "#b28500" },
		["@lsp.type.selfTypeKeyword"] = { fg = "#c94c16" },
		["@lsp.typemod.type.defaultLibrary"] = { fg = "#268bd3" },
		["@lsp.typemod.typeAlias.defaultLibrary"] = { fg = "#268bd3" },
		["@lsp.typemod.enumMember.defaultLibrary"] = { fg = "#c94c16" },
		["@lsp.typemod.function.defaultLibrary"] = { fg = "#c94c16" },
		["@lsp.typemod.macro.defaultLibrary"] = { fg = "#c94c16" },
		["@lsp.typemod.method.defaultLibrary"] = { fg = "#c94c16" },
		["@lsp.typemod.variable.defaultLibrary"] = { fg = "#c94c16" },
		["@lsp.typemod.variable.static"] = { fg = "#29a298" },
		LspInlayHint = { fg = "#6d71c4", bg = "#242759" },
		LspReferenceText = { bg = "#541131" },
		LspReferenceRead = { bg = "#541131" },
		LspReferenceWrite = { bg = "#541131" },
		DiagnosticVirtualTextError = { fg = "#db302d", bg = "#570f0e" },
		DiagnosticVirtualTextWarn = { fg = "#b28500", bg = "#332700" },
		DiagnosticVirtualTextInfo = { fg = "#268bd3", bg = "#0f3856" },
		DiagnosticVirtualTextHint = { fg = "#29a298", bg = "#103a3c" },
	},
}

-- Fleury: the colours of fleury.nvim, the theme this config used before the
-- hand-built ones. Bronze text on near black, golden keywords, orange strings,
-- burnt-orange functions, blue fields; the bar keeps its yellow/green modes.
M.fleury = {
	bg0 = "#0e0e0e",
	bg = "#0c0c0c",
	bg1 = "#1c1c1c",
	bg2 = "#262626",
	bg3 = "#003939",
	line = "#404040",
	guide = "#212121",
	mute = "#404040",
	comment = "#95a99f",
	dim = "#8a8a8a",
	fg = "#b99468",
	bright = "#e4e4ef",

	keyword = "#f0c674",
	string = "#ffaa00",
	constant = "#ffaa00",
	type = "#edb211",
	func = "#de451f",
	field = "#2895c7",
	module = "#edb211",
	param = "#2895c7",
	special = "#dc7575",

	red = "#f43841",
	yellow = "#f0c674",
	green = "#66bc11",
	blue = "#2895c7",
	teal = "#8ffff2",
	purple = "#9e95c7",
	orange = "#de451f",

	accent = "#fcaa05",
	accent2 = "#edb211",
	banner = { "#fcaa05", "#de451f" },
	mode = { n = "#ffdd33", i = "#73c936", v = "#96a6c8", r = "#f43841", c = "#cc8c3c", t = "#73c936" },

	hl = {
		-- editor
		CursorLineNr = { fg = "#b99468", bold = true },
		PmenuSel = { fg = "#fcaa05", bg = "#63523d", bold = true },
		PmenuMatchSel = { fg = "#fcaa05", bg = "#63523d", bold = true },
		Search = { fg = "#000000", bg = "#f0bb0c" },
		IncSearch = { fg = "#000000", bg = "#f0500c" },
		CurSearch = { fg = "#000000", bg = "#f0500c" },
		MatchParen = { bg = "#2f2f38", bold = true },
		Title = { fg = "#fcaa05", bold = true },
		Directory = { fg = "#edb211" },
		LspInlayHint = { fg = "#6f8078", italic = true },

		-- syntax: bronze punctuation, pink builtins and imports, nothing bold
		Operator = { fg = "#b99468" },
		Delimiter = { fg = "#b99468" },
		Function = { fg = "#de451f" },
		PreProc = { fg = "#dc7575" },
		Include = { fg = "#dc7575" },
		Define = { fg = "#dc7575" },
		Macro = { fg = "#dc7575" },
		PreCondit = { fg = "#dc7575" },
		SpecialChar = { fg = "#8ffff2" },
		SpecialComment = { fg = "#66bc11" },
		Tag = { fg = "#edb211" },
		["@operator"] = { fg = "#b99468" },
		["@punctuation.delimiter"] = { fg = "#b99468" },
		["@punctuation.bracket"] = { fg = "#b99468" },
		["@tag.delimiter"] = { fg = "#b99468" },
		["@tag.attribute"] = { fg = "#edb211" },
		["@function"] = { fg = "#de451f" },
		["@function.method"] = { fg = "#de451f" },
		["@function.builtin"] = { fg = "#dc7575" },
		["@function.macro"] = { fg = "#dc7575" },
		["@variable.builtin"] = { fg = "#dc7575" },
		["@constant.builtin"] = { fg = "#dc7575" },
		["@constant.macro"] = { fg = "#dc7575" },
		["@module.builtin"] = { fg = "#edb211" },
		["@type.builtin"] = { fg = "#edb211" },
		["@keyword.return"] = { fg = "#f0c674" },
		["@keyword.import"] = { fg = "#dc7575" },
		["@string.escape"] = { fg = "#8ffff2" },
		["@string.regexp"] = { fg = "#8ffff2" },
		["@string.special"] = { fg = "#8ffff2" },
		["@comment.documentation"] = { fg = "#66bc11" },
		["@markup.raw"] = { fg = "#66bc11" },
	},
}

-- Near black with loud yellow: the look this config started with, tightened up.
M.cracked = {
	bg0 = "#070707",
	bg = "#0c0c0c",
	bg1 = "#161616",
	bg2 = "#232323",
	bg3 = "#3a3320",
	line = "#3a3a3a",
	guide = "#1d1d1d",
	mute = "#525252",
	comment = "#7f8a84",
	dim = "#9c9c9c",
	fg = "#e4e4ef",
	bright = "#ffffff",

	keyword = "#ffdd33",
	string = "#73c936",
	constant = "#9e95c7",
	type = "#cc8c3c",
	func = "#f0623c",
	field = "#c7d0e0",
	module = "#96a6c8",
	param = "#96a6c8",
	special = "#cc8c3c",

	red = "#f43841",
	yellow = "#ffdd33",
	green = "#73c936",
	blue = "#96a6c8",
	teal = "#5fb3a1",
	purple = "#9e95c7",
	orange = "#cc8c3c",

	accent = "#ffdd33",
	accent2 = "#f0623c",
	banner = { "#ffdd33", "#f0623c" },
	mode = { n = "#ffdd33", i = "#73c936", v = "#96a6c8", r = "#f43841", c = "#cc8c3c", t = "#9e95c7" },
}

return M
