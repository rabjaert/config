-- Installer for language servers, formatters and linters. Open with :Mason.
-- Also installs everything in `tools` from languages.lua.
return {
  "mason-org/mason.nvim",
  lazy = false,
  config = function()
    require("mason").setup()

    local tools = dofile(vim.fn.stdpath("config") .. "/languages.lua").tools or {}
    local registry = require("mason-registry")
    registry.refresh(function()
      for _, name in ipairs(tools) do
        local ok, pkg = pcall(registry.get_package, name)
        if ok and not pkg:is_installed() then
          pkg:install()
        end
      end
    end)
  end,
}
