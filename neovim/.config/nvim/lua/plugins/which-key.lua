-- Popup showing available keymaps/groups as you type a prefix like
-- <leader>d or <leader>r, so the debug/run namespaces stay discoverable
-- without memorizing every letter. Auto-discovers each keymap's own `desc`
-- field from dap.lua/overseer.lua/etc - only the group headers need
-- registering here.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    spec = {
      { "<leader>d", group = "Debug", icon = "🐞" },
      { "<leader>r", group = "Run", icon = "▶" },
      { "<leader>f", group = "Find" },
      { "<leader>e", group = "Explorer" },
      { "<leader>h", group = "HTTP" },
      { "<leader>c", group = "Coverage" },
      { "<leader>l", group = "LSP" },
    },
  },
}
