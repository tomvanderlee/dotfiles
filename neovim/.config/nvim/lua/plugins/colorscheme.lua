return {
  "mhinz/vim-janah",
  lazy = false,
  priority = 1000,
  config = function()
    local ok = pcall(vim.cmd.colorscheme, "janah")
    if not ok then
      vim.cmd.colorscheme("desert")
      return
    end

    -- vim-janah predates floating windows and never defines NormalFloat/
    -- FloatBorder, so they fall back to Neovim's near-black default and any
    -- floating UI (:Mason, :Lazy, which-key's popup, ...) renders as a
    -- mismatched black box. Match them to janah's own Normal/Comment colors.
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#262626", fg = "#dadada" })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = "#262626", fg = "#585858" })
  end,
}
