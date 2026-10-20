-- Dired-ish file management: edit directories as buffers.
return {
  "stevearc/oil.nvim",
  lazy = false,   -- needed to take over `nvim .`
  keys = {
    { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
    { "<leader>d", "<cmd>Oil<cr>", desc = "Dired" },
  },
  opts = {
    default_file_explorer = true,
    columns = { "permissions", "size", "mtime" },  -- dired -alh feel
    view_options = { show_hidden = true },
  },
}
