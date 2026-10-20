return {
	"ajdm-jakiur/fleury.nvim",
	lazy = false, -- load during startup, not on demand
	priority = 1000, -- load before other plugins so highlights aren't overridden
	config = function()
		-- Active when vim.g.theme = "fleury" (set in lua/config/options.lua)
		if vim.g.theme == "fleury" then
			vim.cmd.colorscheme("fleury")
		end
	end,
}
