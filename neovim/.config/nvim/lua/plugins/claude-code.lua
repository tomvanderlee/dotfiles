return {
  "greggh/claude-code.nvim",
  lazy = false,
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = { "ClaudeCode", "ClaudeCodeContinue", "ClaudeCodeResume", "ClaudeCodeVerbose" },
  config = function()
    require("claude-code").setup({ window = { position = "vertical botright" } })

    -- :restart handling. The Claude process dies with the old server, and the
    -- restored session leaves an empty stub buffer (named claude-code-<root>
    -- on the first restart, term://...:claude on later ones). The plugin
    -- doesn't know about the stub and fails with E95 when it tries to give its
    -- own terminal that name. So:
    --   1. just before exit, remember whether a Claude window was showing,
    --   2. after the restored session loads, drop the stubs,
    --   3. if a Claude window was showing, start Claude again (resuming the
    --      last conversation) in the plugin's usual window.
    local group = vim.api.nvim_create_augroup("claude_code_session", { clear = true })
    local marker = vim.fn.stdpath("state") .. "/claude-code-restart"

    local function is_claude_buf(buf)
      local name = vim.api.nvim_buf_get_name(buf)
      return name:match("claude%-code%-") ~= nil or name:match("^term://.*:claude[ %s]?") ~= nil
    end

    vim.api.nvim_create_autocmd("VimLeavePre", {
      group = group,
      callback = function()
        local open = false
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          if is_claude_buf(vim.api.nvim_win_get_buf(win)) then
            open = true
          end
        end
        pcall(vim.fn.writefile, { open and vim.fn.getcwd() or "" }, marker)
      end,
    })

    vim.api.nvim_create_autocmd("SessionLoadPost", {
      group = group,
      callback = function()
        if vim.v.startreason ~= "restart" then
          return
        end
        local cur = vim.api.nvim_get_current_win()

        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if is_claude_buf(buf) then
            for _, win in ipairs(vim.fn.win_findbuf(buf)) do
              if #vim.api.nvim_list_wins() > 1 then
                pcall(vim.api.nvim_win_close, win, true)
              end
            end
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
        end

        local ok, lines = pcall(vim.fn.readfile, marker)
        pcall(vim.uv.fs_unlink, marker)
        if not (ok and lines[1] == vim.fn.getcwd()) then
          return
        end
        vim.schedule(function()
          if not vim.api.nvim_win_is_valid(cur) then
            cur = vim.api.nvim_get_current_win()
          end
          vim.cmd("ClaudeCodeContinue")
          vim.api.nvim_set_current_win(cur)
          -- the plugin queues a startinsert for its terminal; don't let it
          -- leave the editing window in insert mode
          vim.schedule(function()
            vim.cmd("stopinsert")
          end)
        end)
      end,
    })
  end,
}
