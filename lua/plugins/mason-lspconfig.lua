-- Bridges Mason and the built-in LSP client: installs the servers listed in
-- languages.lua and calls vim.lsp.enable() for everything Mason has installed.
-- nvim-lspconfig supplies the ready-made server configs.
return {
  "mason-org/mason-lspconfig.nvim",
  lazy = false,
  dependencies = {
    "mason-org/mason.nvim",
    "neovim/nvim-lspconfig",
  },
  opts = function()
    local langs = dofile(vim.fn.stdpath("config") .. "/languages.lua")
    return {
      ensure_installed = langs.lsp,
      automatic_enable = true,
    }
  end,
}
