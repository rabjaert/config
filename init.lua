-- Neovim config (Tsoding + ThePrimeagen inspired). Requires Neovim 0.12+.
-- See README.md for what to install first and the full keymap list.
--
-- Layout:
--   languages.lua  tree-sitter parsers, language servers, formatters
--   lua/config/    core settings (options, lazy bootstrap, keymaps, autocmds, lsp)
--   lua/plugins/   one file per plugin, auto-loaded by lazy.nvim

require("config.options") -- leader must be set before plugins load
require("config.lazy")
require("config.keymaps")
require("config.autocmds")
require("config.lsp")
require("config.ui")
