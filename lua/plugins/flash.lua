-- Jump anywhere on screen: press s, type the first two letters of where you
-- want to go, then the label letter that appears there.
return {
	"folke/flash.nvim",
	keys = {
		{
			"s",
			function()
				require("flash").jump()
			end,
			mode = { "n", "x" },
			desc = "Jump to text on screen",
		},
	},
	opts = {
		-- the label sits between the letters instead of covering one
		label = { style = "inline", uppercase = false, format = function(o)
			return { { " " .. o.match.label .. " ", o.hl_group } }
		end },
		modes = { char = { enabled = false } }, -- leave f, t, ; and , as they are
	},
}
