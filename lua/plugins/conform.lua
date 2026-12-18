-- Format on save. Formatters per filetype are listed in languages.lua.
return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>=",
      function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
      desc = "Format buffer",
    },
  },
  opts = function()
    local langs = dofile(vim.fn.stdpath("config") .. "/languages.lua")
    return {
      formatters_by_ft = langs.formatters,
      format_on_save = function(buf)
        if vim.tbl_contains(langs.no_format_on_save or {}, vim.bo[buf].filetype) then
          return
        end
        return { timeout_ms = 1000, lsp_format = "fallback" }
      end,
    }
  end,
}
