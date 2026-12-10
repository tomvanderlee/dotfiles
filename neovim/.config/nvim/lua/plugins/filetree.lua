return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  lazy = false,
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  keys = {
    { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Toggle file explorer" },
  },
  config = function()
    require("neo-tree").setup({
      close_if_last_window = true,
      -- Overrides the default list (which this extends), so keep its entries.
      open_files_do_not_replace_types = {
        "terminal",
        "Trouble",
        "qf",
        "edgy",
        "OverseerList",
        "OverseerOutput",
      },
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
        },
      },
    })

    -- Open neo-tree when no file is specified (mirrors the vimrc's old
    -- NERDTree auto-open behavior), but not when nvim is reading stdin.
    local augroup = vim.api.nvim_create_augroup("neotree_auto", { clear = true })
    vim.api.nvim_create_autocmd("StdinReadPre", {
      group = augroup,
      callback = function()
        vim.g.std_in = 1
      end,
    })
    vim.api.nvim_create_autocmd("VimEnter", {
      group = augroup,
      callback = function()
        -- After :restart the session file recreates the neo-tree window itself
        -- (as an empty stub); opening it here first makes that fail with E95
        -- and aborts the rest of the restore. SessionLoadPost below handles it.
        if vim.v.startreason == "restart" then
          return
        end
        if vim.fn.argc() == 0 and vim.g.std_in == nil then
          vim.cmd("Neotree show")
        end
      end,
    })
    -- Replace the stub neo-tree windows a restored session leaves behind with
    -- a real tree.
    vim.api.nvim_create_autocmd("SessionLoadPost", {
      group = augroup,
      callback = function()
        local had_tree = false
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          local buf = vim.api.nvim_win_get_buf(win)
          if vim.api.nvim_buf_get_name(buf):match("neo%-tree filesystem") then
            had_tree = true
            if #vim.api.nvim_list_wins() > 1 then
              vim.api.nvim_win_close(win, true)
            end
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
        end
        if had_tree then
          vim.schedule(function()
            local cur = vim.api.nvim_get_current_win()
            vim.cmd("Neotree show")
            if vim.api.nvim_win_is_valid(cur) then
              vim.api.nvim_set_current_win(cur)
            end
          end)
        end
      end,
    })
  end,
}
