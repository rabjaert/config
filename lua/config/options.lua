vim.g.mapleader = " "
vim.g.maplocalleader = " "

local o = vim.opt

-- Linjenummer
o.number = true
o.relativenumber = true
o.cursorline = true
o.cursorlineopt = "number" -- uthev bare linjenummeret (temaet kan velge hele linjen)
o.signcolumn = "yes" -- git-merker fra gitsigns
o.statuscolumn = "%l %s" -- linjenummer først, så git-merket

-- Innrykk: 2 mellomrom
o.expandtab = true
o.tabstop = 2
o.shiftwidth = 2
o.softtabstop = -1 -- følger shiftwidth

-- Visning
o.wrap = false
o.scrolloff = 5
o.smoothscroll = true
o.termguicolors = true
o.laststatus = 3 -- én statuslinje for alle vinduer
o.colorcolumn = "100"
o.winborder = "rounded" -- avrundede kanter på flytende vinduer (0.11+)
o.fillchars = { eob = " " } -- fjern ~ etter slutten av filen
o.list = true
o.listchars = {
	tab = "» ",
	trail = "·",
	nbsp = "␣",
	leadmultispace = "│ ", -- innrykkslinjer
	extends = "›",
	precedes = "‹",
}
o.guifont = "Iosevka:h20" -- for GUI-er som Neovide

-- Input
o.mouse = "" -- kun tastatur
o.ttimeoutlen = 10 -- Esc registreres med en gang (standard er 50 ms)
o.virtualedit = "block" -- <C-v> kan gå forbi slutten av korte linjer

-- Filer
o.swapfile = false
o.backup = false
o.undofile = true

-- Søk
o.ignorecase = true
o.smartcase = true
o.hlsearch = false
o.incsearch = true
o.inccommand = "split" -- live forhåndsvisning av :s

-- Vinduer
o.splitright = true
o.splitbelow = true

-- Completion
o.completeopt = { "menuone", "noselect", "popup" }

-- Blink teksten du kopierer
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.on_yank({ timeout = 200 })
	end,
})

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
