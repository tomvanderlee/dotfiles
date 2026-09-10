return {
  "ctrlpvim/ctrlp.vim",
  init = function()
    -- Use ripgrep for listing files (fast, respects .gitignore)
    if vim.fn.executable("rg") == 1 then
      vim.g.ctrlp_user_command = 'rg %s --files --color=never --glob ""'
      vim.g.ctrlp_use_caching = 0
    end
  end,
}
