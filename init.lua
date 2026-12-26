require("config.options") -- leader must be set before plugins load
require("theme").setup("ember") -- colours first, so nothing flashes unstyled
require("config.lazy")
require("config.keymaps")
require("config.autocmds")
require("config.lsp")
require("config.ui")
require("config.dashboard")
