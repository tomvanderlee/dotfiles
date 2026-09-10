return {
  "saghen/blink.cmp",
  version = "*", -- use a release with a prebuilt fuzzy-matcher binary
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    keymap = { preset = "super-tab" },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
  },
}
