return {
  "greggh/claude-code.nvim",
  lazy = false,
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = { "ClaudeCode", "ClaudeCodeContinue", "ClaudeCodeResume", "ClaudeCodeVerbose" },
  config = function()
    require("claude-code").setup({ window = { position = "vertical botright" } })

    -- A restored session (e.g. after :restart) can leave a plain, non-terminal
    -- buffer named claude-code-<root>. The plugin doesn't know about it and
    -- fails with E95 when it tries to give its own terminal that name, so drop
    -- such stubs once the session is loaded.
    vim.api.nvim_create_autocmd("SessionLoadPost", {
      group = vim.api.nvim_create_augroup("claude_code_session", { clear = true }),
      callback = function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          local name = vim.api.nvim_buf_get_name(buf)
          if name:match("claude%-code%-") and vim.bo[buf].buftype ~= "terminal" then
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
        end
      end,
    })
  end,
}
