-- Shows available keybindings after you press <space> (or any prefix) and pause.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    delay = 200,
    spec = {
      { "<leader>T", group = "tmux (Ctrl-a)" },
    },
  },
}
