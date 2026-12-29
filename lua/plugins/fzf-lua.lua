-- Fuzzy finder: files, grep, buffers, symbols.
-- Requires `fzf` and `ripgrep`; `fd` is optional but makes file search faster.
return {
  "ibhagwan/fzf-lua",
  cmd = "FzfLua",
  keys = {
    { "<leader>f", "<cmd>FzfLua files<cr>", desc = "Find file" },
    { "<C-p>", "<cmd>FzfLua git_files<cr>", desc = "Find file in git repo" },
    { "<leader>b", "<cmd>FzfLua buffers<cr>", desc = "Switch buffer" },
    { "<leader>/", "<cmd>FzfLua live_grep<cr>", desc = "Grep project" },
    { "<leader>F", "<cmd>FzfLua live_grep<cr>", desc = "Grep project" },
    { "<leader>*", "<cmd>FzfLua grep_cword<cr>", desc = "Grep word under cursor" },
    { "<leader>o", "<cmd>FzfLua oldfiles<cr>", desc = "Recent files" },
    { "<leader>x", "<cmd>FzfLua commands<cr>", desc = "Commands (M-x)" },
    { "<leader>?", "<cmd>FzfLua helptags<cr>", desc = "Search help" },
    { "<leader><leader>", "<cmd>FzfLua resume<cr>", desc = "Resume last search" },
  },
  opts = {
    fzf_colors = true, -- fzf itself follows the colorscheme
    winopts = { height = 0.85, width = 0.85, preview = { layout = "vertical" } },
    prompt = "\u{f054} ",
    files = { prompt = "\u{f15b}  " },
    grep = { prompt = "\u{f002}  " },
  },
}
