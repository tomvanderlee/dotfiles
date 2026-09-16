-- Detects each buffer's actual indentation/spacing on open and sets
-- shiftwidth/tabstop/expandtab to match, rather than relying solely on
-- ftplugin defaults (e.g. ftplugin/python.lua) or global options.opt.
return {
  "nmac427/guess-indent.nvim",
  event = { "BufReadPost", "BufNewFile" },
  opts = {},
}
