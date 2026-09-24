return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    refresh = { statusline = 1000 },
    sections = {
      lualine_z = { "location", { function() return os.date("%H:%M") end } },
    },
  },
}
