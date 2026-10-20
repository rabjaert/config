-- Mirrors Tsoding's .emacs: no tabs, relative numbers, quiet UI.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Colour theme: "fleury" or "gruvbox" (black + yellow)
vim.g.theme = "fleury"

local o = vim.opt
o.number = true
o.relativenumber = true -- display-line-numbers-type 'relative
o.expandtab = true -- indent-tabs-mode nil
o.tabstop = 4
o.shiftwidth = 4
o.softtabstop = 4
o.smartindent = true
o.wrap = false
o.scrolloff = 5
o.termguicolors = true
o.cursorline = false
o.signcolumn = "no"
o.laststatus = 2
o.mouse = "" -- keyboard only
o.swapfile = false
o.backup = false
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.hlsearch = false
o.incsearch = true
o.splitright = true
o.splitbelow = true
o.list = true -- whitespace-mode
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.guifont = "Iosevka:h20" -- for GUIs like Neovide; use Iosevka in your terminal too
o.completeopt = { "menuone", "noselect", "popup" }

-- Command-line completion
o.path:append("**")
o.wildmenu = true
o.wildmode = "longest:full,full"
o.wildignore:append({ "*.o", "*.a", "*/build/*", "*/.git/*", "*/node_modules/*", "*/target/*" })

-- Clipboard over OSC 52, for SSH sessions and VMs like Lima that have no
-- clipboard of their own. Yanking to "+ (e.g. <space>y) is sent through the
-- terminal to the macOS clipboard. Pasting from macOS: use Cmd-V in the
-- terminal; reading the clipboard via OSC 52 is blocked or prompts in most
-- terminals, so "+p just pastes Neovim's last yank instead.
local has_gui_clipboard = vim.fn.has("mac") == 1 or (vim.env.DISPLAY ~= nil or vim.env.WAYLAND_DISPLAY ~= nil)
if vim.env.SSH_TTY or not has_gui_clipboard then
	local osc52 = require("vim.ui.clipboard.osc52")
	local function paste()
		return { vim.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
	end
	vim.g.clipboard = {
		name = "OSC 52",
		copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
		paste = { ["+"] = paste, ["*"] = paste },
	}
end
