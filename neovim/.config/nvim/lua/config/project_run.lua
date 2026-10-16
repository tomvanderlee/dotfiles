-- Single-source-of-truth helper for project-local run/debug configs, meant
-- to be called once per config from a project's `.nvim.lua` (requires
-- `opt.exrc` - see options.lua - and trusting the file once via
-- `:help :trust`). One call registers both an overseer run task and a
-- matching nvim-dap debug config, so a project states its command once
-- instead of repeating it across a separate run-file and debug-file.
--
-- Example .nvim.lua (script invocation):
--   require("config.project_run").python({
--     name = "Run app",
--     program = vim.fn.getcwd() .. "/main.py",
--     args = { "--flag" }, -- optional, shared by both run and debug
--   })
--
-- Example .nvim.lua (module invocation, `python -m <module>`):
--   require("config.project_run").python({
--     name = "Run app",
--     module = "fastapi",
--     args = { "dev", "app" },
--   })
--
-- This shows "Run app" in the <leader>rr picker (plain execution) and in
-- the <leader>dc picker (same script/module, under debugpy, breakpoints
-- included). If <cwd>/.venv exists, both get VIRTUAL_ENV/PATH pointed at
-- it, same as `uv run` (or `source .venv/bin/activate`) would - and the
-- debug config additionally gets pythonPath set to that venv's interpreter,
-- since debugpy runs the script with the literal interpreter it's told
-- rather than resolving `python3` via PATH.
--
-- Example .nvim.lua (Node, script invocation):
--   require("config.project_run").node({
--     name = "Run app",
--     program = vim.fn.getcwd() .. "/index.js",
--     args = { "--flag" }, -- optional, shared by both run and debug
--   })
--
-- Example .nvim.lua (Node, `npm run <script>` invocation):
--   require("config.project_run").node({
--     name = "Run app",
--     npmScript = "dev",
--   })

-- Example .nvim.lua (any installed program, e.g. ttun - overseer task only,
-- no debug config):
--   require("config.project_run").command({
--     name = "ttun",
--     cmd = "ttun",             -- program name/path, or a full { "prog", "arg" } list
--     args = { "-p", "8080" },  -- optional
--     cwd = vim.fn.getcwd(),    -- optional
--     env = { FOO = "bar" },    -- optional
--   })

local M = {}

local function venv_dir()
  local venv = vim.fn.getcwd() .. "/.venv"
  if vim.fn.isdirectory(venv) == 0 then
    return nil
  end
  return venv
end

local function venv_env(venv)
  return {
    VIRTUAL_ENV = venv,
    PATH = venv .. "/bin:" .. vim.env.PATH,
  }
end

function M.python(opts)
  assert(opts.name, "project_run.python: opts.name is required")
  assert(opts.program or opts.module, "project_run.python: opts.program or opts.module is required")

  local venv = venv_dir()
  local env = venv and venv_env(venv) or nil
  -- Resolve the interpreter to the venv's own binary rather than relying on
  -- env.PATH below: jobstart/libuv resolves a bare "python3" against the
  -- *parent* process's PATH, not the child job's env, so a PATH override
  -- alone silently falls through to the system interpreter.
  local python = venv and (venv .. "/bin/python3") or "python3"
  local cmd = opts.module and { python, "-m", opts.module } or { python, opts.program }

  require("overseer").register_template({
    name = opts.name,
    builder = function()
      return {
        cmd = cmd,
        args = opts.args,
        name = opts.name,
        env = env,
      }
    end,
  })

  local dap = require("dap")
  dap.configurations.python = dap.configurations.python or {}
  table.insert(dap.configurations.python, {
    type = "python",
    request = "launch",
    name = opts.name,
    program = opts.program,
    module = opts.module,
    args = opts.args,
    env = env,
    -- nvim-dap-python only auto-detects an interpreter (VIRTUAL_ENV env var,
    -- then a venv/.venv/env/.env folder search) when pythonPath/python isn't
    -- already set - and debugpy needs the literal interpreter path here
    -- regardless, same reason `cmd` above uses the venv binary directly
    -- rather than a bare `python3` resolved via env.PATH: it spawns the
    -- interpreter directly, not through a shell that'd do that resolution.
    -- Set it explicitly from the same .venv we already found, so debugging
    -- doesn't depend on that separate heuristic agreeing with us - without
    -- this, a missed/wrong guess falls back to debugpy's own adapter venv,
    -- which can't see the project's installed packages.
    pythonPath = venv and (venv .. "/bin/python") or nil,
  })
end

-- Node has no venv-style interpreter juggling to do - node_modules
-- resolution is automatic - so this is a straight translation of opts into
-- an overseer task plus a pwa-node dap config, into all four JS/TS
-- filetypes (dap_node.lua registers the same four for its own defaults).
function M.node(opts)
  assert(opts.name, "project_run.node: opts.name is required")
  assert(opts.program or opts.npmScript, "project_run.node: opts.program or opts.npmScript is required")

  local cmd = opts.npmScript and { "npm", "run", opts.npmScript } or { "node", opts.program }

  require("overseer").register_template({
    name = opts.name,
    builder = function()
      return {
        cmd = cmd,
        args = opts.args,
        name = opts.name,
      }
    end,
  })

  -- A fresh table per filetype - nvim-dap's session setup can stash
  -- bookkeeping fields onto a running config, so the four filetypes
  -- shouldn't share one table instance.
  local function config()
    local c = {
      type = "pwa-node",
      request = "launch",
      name = opts.name,
      args = opts.args,
      cwd = vim.fn.getcwd(),
    }
    if opts.npmScript then
      c.runtimeExecutable = "npm"
      c.runtimeArgs = { "run", opts.npmScript }
    else
      c.program = opts.program
    end
    return c
  end

  local dap = require("dap")
  for _, filetype in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
    dap.configurations[filetype] = dap.configurations[filetype] or {}
    table.insert(dap.configurations[filetype], config())
  end
end

-- Go: `go run <package>` as an overseer task plus a delve launch config.
-- opts.package is a package path or directory (default "."); opts.args are
-- passed to the program.
function M.go(opts)
  assert(opts.name, "project_run.go: opts.name is required")

  local package = opts.package or "."

  require("overseer").register_template({
    name = opts.name,
    builder = function()
      return {
        cmd = { "go", "run", package },
        args = opts.args,
        name = opts.name,
      }
    end,
  })

  local dap = require("dap")
  dap.configurations.go = dap.configurations.go or {}
  table.insert(dap.configurations.go, {
    type = "delve",
    request = "launch",
    name = opts.name,
    program = package,
    args = opts.args,
  })
end

-- Rust: `cargo run` as an overseer task. The debug config launches the built
-- binary (opts.program, default target/debug/<opts.bin>) under codelldb, so
-- it needs `cargo build` first; opts.bin selects `--bin <name>` for the run.
function M.rust(opts)
  assert(opts.name, "project_run.rust: opts.name is required")

  local cmd = { "cargo", "run" }
  if opts.bin then
    vim.list_extend(cmd, { "--bin", opts.bin })
  end
  if opts.args then
    cmd[#cmd + 1] = "--"
  end

  require("overseer").register_template({
    name = opts.name,
    builder = function()
      return {
        cmd = cmd,
        args = opts.args,
        name = opts.name,
      }
    end,
  })

  local program = opts.program or (opts.bin and (vim.fn.getcwd() .. "/target/debug/" .. opts.bin))
  if program then
    local dap = require("dap")
    dap.configurations.rust = dap.configurations.rust or {}
    table.insert(dap.configurations.rust, {
      type = "codelldb",
      request = "launch",
      name = opts.name,
      program = program,
      args = opts.args,
      cwd = vim.fn.getcwd(),
    })
  end
end

-- Run an arbitrary installed program as an overseer task. There's no
-- generic debugger for an unknown binary, so no dap config is registered.
function M.command(opts)
  assert(opts.name, "project_run.command: opts.name is required")
  assert(opts.cmd, "project_run.command: opts.cmd is required")

  require("overseer").register_template({
    name = opts.name,
    builder = function()
      return {
        cmd = opts.cmd,
        args = opts.args,
        name = opts.name,
        cwd = opts.cwd,
        env = opts.env,
      }
    end,
  })
end

return M
