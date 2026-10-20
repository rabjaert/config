-- Magit clone. Needs `git` on your PATH.
return {
  "NeogitOrg/neogit",
  cmd = "Neogit",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "sindrets/diffview.nvim",          -- side-by-side diffs
    "ibhagwan/fzf-lua",               -- pickers for branches, commits etc.
  },
  keys = {
    { "<leader>g", "<cmd>Neogit<cr>", desc = "Git status (Magit)" },
  },
  opts = {
    integrations = { diffview = true, fzf_lua = true },
  },
}
