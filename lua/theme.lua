-- The Rosé Pine colours for what this config draws itself: the bars
-- (lua/config/ui.lua) and the home screen (lua/config/dashboard.lua).
-- The editor's colours come from the plugin, see lua/plugins/rose-pine.lua.
local M = {}

M.palette = {
	bg0 = "#13111c", -- text on coloured blocks
	bg = "#191724",
	bg2 = "#26233a", -- blocks in the bar
	mute = "#6e6a86",
	comment = "#6e6a86",
	dim = "#908caa",
	fg = "#e0def4",
	bright = "#ffffff",

	red = "#eb6f92",
	yellow = "#f6c177",
	green = "#9ccfd8",
	blue = "#4f9fbd",
	teal = "#9ccfd8",
	purple = "#c4a7e7",
	orange = "#ebbcba",

	accent = "#ebbcba",
	accent2 = "#c4a7e7",
	banner = { "#eb6f92", "#c4a7e7" }, -- home screen title, top to bottom
	mode = { n = "#ebbcba", i = "#9ccfd8", v = "#c4a7e7", r = "#eb6f92", c = "#f6c177", t = "#9ccfd8" },
}

---Mix two "#rrggbb" colours; `t` is how much of `a` to keep (0..1).
function M.mix(a, b, t)
	local function channel(i)
		local x, y = tonumber(a:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
		return math.floor(x * t + y * (1 - t) + 0.5)
	end
	return ("#%02x%02x%02x"):format(channel(2), channel(4), channel(6))
end

return M
