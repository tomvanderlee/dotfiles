return {
  "mhinz/vim-janah",
  lazy = false,
  priority = 1000,
  config = function()
    local ok = pcall(vim.cmd.colorscheme, "janah")
    if not ok then
      vim.cmd.colorscheme("desert")
    end
  end,
}
