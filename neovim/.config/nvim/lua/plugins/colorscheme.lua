return {
  "loctvl842/monokai-pro.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("monokai-pro").setup()
    local ok = pcall(vim.cmd.colorscheme, "monokai-pro")
    if not ok then
      vim.cmd.colorscheme("desert")
    end
  end,
}
