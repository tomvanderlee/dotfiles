-- Run requests from .http files (IntelliJ/VSCode compatible) with
-- `<leader>h*` keymaps (hr = run, he = env, hc = copy curl, ...). Needs
-- `curl`. The upstream nvim-cmp dependency is skipped: completion here is
-- blink.cmp.
return {
  "heilgar/nvim-http-client",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
  },
  ft = { "http", "rest" },
  config = function()
    require("http_client").setup({
      default_env_file = ".env.json",
      request_timeout = 30000,
      split_direction = "right",
      create_keybindings = true,
      user_agent = "heilgar/nvim-http-client",
      profiling = {
        enabled = true,
        show_in_response = true,
        detailed_metrics = true,
      },
    })
    pcall(require("telescope").load_extension, "http_client")
  end,
}
