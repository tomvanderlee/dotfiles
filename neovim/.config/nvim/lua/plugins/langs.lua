return {
  {
    "chase/vim-ansible-yaml",
    cond = function()
      return vim.fn.executable("ansible") == 1
    end,
  },
  {
    "hashivim/vim-terraform",
    cond = function()
      return vim.fn.executable("terraform") == 1
    end,
  },
}
