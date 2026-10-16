-- Rust adapter + default launch config, wired to codelldb, which dap.lua's
-- mason-nvim-dap ensure_installed installs. Mason puts its bin dir on PATH,
-- so `codelldb` is resolved by name (see dap_go.lua for the same approach).
-- The binary must be built first (`cargo build`); the config only asks which
-- executable under target/debug/ to run.
local M = {}

local function configurations()
  return {
    {
      type = "codelldb",
      request = "launch",
      name = "Launch executable",
      program = function()
        return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
      end,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
  }
end

function M.setup()
  local dap = require("dap")
  dap.adapters.codelldb = {
    type = "server",
    port = "${port}",
    executable = {
      command = "codelldb",
      args = { "--port", "${port}" },
    },
  }
  dap.configurations.rust = configurations()
end

return M
