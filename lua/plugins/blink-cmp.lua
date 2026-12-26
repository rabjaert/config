-- Completion popup. Replaces the built-in LSP completion.
--   <C-space> open    <C-n>/<C-p> next/prev    <C-y> accept    <C-e> close
return {
  "saghen/blink.cmp",
  version = "1.*",   -- uses prebuilt binaries for the fast fuzzy matcher
  event = { "InsertEnter", "CmdlineEnter" },
  opts = {
    keymap = { preset = "default" },
    appearance = { nerd_font_variant = "mono", kind_icons = { Text = "\u{ea93}" } },
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 150 },
      menu = {
        border = "none",
        draw = {
          -- the name, then its kind as icon and word (Function, Field, ...)
          columns = { { "label", "label_description", gap = 1 }, { "kind_icon", "kind", gap = 1 } },
        },
      },
    },
    signature = { enabled = true },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
}
