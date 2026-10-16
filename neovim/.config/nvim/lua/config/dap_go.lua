-- Go adapter + default launch configs, wired to delve (`dlv dap`), which
-- dap.lua's mason-nvim-dap ensure_installed installs. Mason puts its bin
-- dir on PATH, so `dlv` is resolved by name and no install-path lookup or
-- install-completion hook is needed (unlike dap_node.lua).
local M = {}

local function configurations()
  return {
    {
      type = "delve",
      name = "Debug file",
      request = "launch",
      program = "${file}",
    },
    {
      type = "delve",
      name = "Debug package",
      request = "launch",
      program = "${fileDirname}",
    },
    {
      type = "delve",
      name = "Debug test (package)",
      request = "launch",
      mode = "test",
      program = "${fileDirname}",
    },
    {
      type = "delve",
      name = "Attach to process",
      request = "attach",
      mode = "local",
      processId = require("dap.utils").pick_process,
    },
  }
end

function M.setup()
  local dap = require("dap")
  dap.adapters.delve = {
    type = "server",
    port = "${port}",
    executable = {
      command = "dlv",
      args = { "dap", "-l", "127.0.0.1:${port}" },
    },
  }
  dap.configurations.go = configurations()
end

return M
