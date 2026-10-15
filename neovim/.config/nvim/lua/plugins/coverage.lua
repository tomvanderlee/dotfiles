-- Shows test coverage in the sign column and a summary popup. It only
-- reads coverage data (e.g. `coverage json` for Python, coverage/lcov.info
-- for JS) - run the tests with coverage yourself, then <leader>cc.
return {
  "andythigpen/nvim-coverage",
  version = "*",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = { "Coverage", "CoverageLoad", "CoverageShow", "CoverageHide", "CoverageToggle", "CoverageClear", "CoverageSummary" },
  keys = {
    { "<leader>cc", "<cmd>Coverage<cr>", desc = "Load & show coverage" },
    { "<leader>ct", "<cmd>CoverageToggle<cr>", desc = "Toggle coverage signs" },
    { "<leader>cs", "<cmd>CoverageSummary<cr>", desc = "Coverage summary" },
    { "<leader>cx", "<cmd>CoverageClear<cr>", desc = "Clear coverage" },
  },
  opts = {
    auto_reload = true,
  },
  -- The plugin is lazy-loaded, so this autoload lives in `init`: if the
  -- directory nvim starts in has a coverage.py `.coverage` data file, load
  -- it and show the signs right away (python reads `.coverage` directly via
  -- `coverage json`, so `coverage` must be on PATH, i.e. venv active; the
  -- autoload is skipped silently when it isn't).
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        if vim.fn.executable("coverage") == 1 and vim.fn.filereadable(vim.fn.getcwd() .. "/.coverage") == 1 then
          require("coverage").load(true)
        end
      end,
    })
  end,
}
