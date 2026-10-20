-- Tree-sitter parsers and queries. Highlighting is enabled in config/autocmds.lua.
-- Languages are listed in languages.lua (next to init.lua).
return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,   -- plugin does not support lazy-loading
  build = ":TSUpdate",
  config = function()
    local langs = dofile(vim.fn.stdpath("config") .. "/languages.lua")
    require("nvim-treesitter").install(langs.treesitter)
  end,
}
