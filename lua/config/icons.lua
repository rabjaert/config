-- lua/config/icons.lua :: file icons for the top bar and the statusline.
--
-- Each entry is a Nerd Font glyph and the palette colour it is drawn in (one
-- of M.colors). A file's whole name is looked up first, then its extension.
-- Add a line here for a file type that shows the plain file icon.
local M = {}

M.colors = { "blue", "yellow", "orange", "red", "green", "teal", "purple", "dim" }

local by_ext = {
	lua = { "\u{e620}", "blue" },
	rs = { "\u{e68b}", "orange" },
	ts = { "\u{e628}", "blue" },
	tsx = { "\u{e625}", "teal" },
	jsx = { "\u{e625}", "teal" },
	js = { "\u{e60c}", "yellow" },
	mjs = { "\u{e60c}", "yellow" },
	cjs = { "\u{e60c}", "yellow" },
	json = { "\u{e60b}", "yellow" },
	jsonc = { "\u{e60b}", "yellow" },
	toml = { "\u{e6b2}", "orange" },
	md = { "\u{e609}", "dim" },
	py = { "\u{e606}", "yellow" },
	tf = { "\u{e69a}", "purple" },
	tfvars = { "\u{e69a}", "purple" },
	hcl = { "\u{e69a}", "purple" },
	html = { "\u{e60e}", "orange" },
	css = { "\u{e614}", "blue" },
	scss = { "\u{e603}", "red" },
	sql = { "\u{e64d}", "dim" },
	yml = { "\u{e6a8}", "purple" },
	yaml = { "\u{e6a8}", "purple" },
	sh = { "\u{e691}", "green" },
	bash = { "\u{e691}", "green" },
	zsh = { "\u{e691}", "green" },
	fish = { "\u{e691}", "green" },
	c = { "\u{e649}", "blue" },
	h = { "\u{e649}", "purple" },
	cpp = { "\u{e646}", "blue" },
	go = { "\u{e627}", "teal" },
	vim = { "\u{e62b}", "green" },
	svg = { "\u{e698}", "yellow" },
	png = { "\u{e60d}", "purple" },
	jpg = { "\u{e60d}", "purple" },
	jpeg = { "\u{e60d}", "purple" },
	gif = { "\u{e60d}", "purple" },
	webp = { "\u{e60d}", "purple" },
	lock = { "\u{e672}", "dim" },
	txt = { "\u{e64e}", "dim" },
	conf = { "\u{e615}", "dim" },
	ini = { "\u{e615}", "dim" },
	csv = { "\u{e64a}", "green" },
	xml = { "\u{e619}", "orange" },
	rb = { "\u{e605}", "red" },
	java = { "\u{e66d}", "red" },
	zig = { "\u{e6a9}", "orange" },
	swift = { "\u{e699}", "orange" },
	kt = { "\u{e634}", "purple" },
	php = { "\u{e608}", "purple" },
	vue = { "\u{e6a0}", "green" },
	svelte = { "\u{e697}", "red" },
}

local by_name = {
	Dockerfile = { "\u{e650}", "blue" },
	Makefile = { "\u{e673}", "orange" },
	LICENSE = { "\u{e60a}", "yellow" },
	[".gitignore"] = { "\u{e65d}", "orange" },
	[".gitattributes"] = { "\u{e65d}", "orange" },
	[".editorconfig"] = { "\u{e652}", "dim" },
	["package.json"] = { "\u{e616}", "red" },
}

local file = { "\u{f016}", "dim" }

---Icon and colour name for a file name (without its folder).
function M.get(name)
	local hit = by_name[name]
	if not hit then
		local ext = name:match("%.([%w_]+)$")
		hit = ext and by_ext[ext:lower()] or file
	end
	return hit[1], hit[2]
end

return M
