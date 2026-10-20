-- Completion popup. Replaces the built-in LSP completion.
--   <C-space> open    <C-n>/<C-p> next/prev    <C-y> accept    <C-e> close
return {
  "saghen/blink.cmp",
  version = "1.*",   -- uses prebuilt binaries for the fast fuzzy matcher
  event = { "InsertEnter", "CmdlineEnter" },
  opts = {
    keymap = { preset = "default" },
    appearance = { nerd_font_variant = "mono" },
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 300 },
    },
    signature = { enabled = true },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
}
