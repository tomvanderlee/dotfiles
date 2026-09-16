return {
  "greggh/claude-code.nvim",
  lazy = false,
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = { "ClaudeCode", "ClaudeCodeContinue", "ClaudeCodeResume", "ClaudeCodeVerbose" },
  config = function()
    require("claude-code").setup({ window = { position = "vertical botright" } })
  end,
}
