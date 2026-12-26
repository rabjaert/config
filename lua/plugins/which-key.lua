-- Shows available keybindings after you press <space> (or any prefix) and pause.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "helix", -- compact panel in the bottom right corner
    delay = 200,
    spec = {
      { "<leader>T", group = "tmux (Ctrl-a)" },
    },
  },
}
