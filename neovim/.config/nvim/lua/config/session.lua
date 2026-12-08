-- Per-folder persistent sessions built on :connect / :detach.
--
-- * `nvim` (or `nvim <folder>`) joins the session for that folder, or becomes
--   its server if none is running.
-- * :qa / :xa / :wqa detach the UI instead of killing the server.
--   :qa! detaches too (no modified-buffer check, buffers stay as they are).
--   :qa!! (or :xa!!) really quits and kills the session.
--   :q / :x / ZZ keep their native behaviour.
-- * `nvim <file>` (or any other arguments) is a plain standalone nvim.
-- Set vim.g.session_disabled = true before this module loads to turn it off.

if vim.g.session_disabled or vim.env.NVIM or #vim.api.nvim_list_uis() == 0 then
  return
end

local args = vim.fn.argv()
local target
if #args == 0 then
  target = vim.fn.getcwd()
elseif #args == 1 and vim.fn.isdirectory(args[1]) == 1 then
  target = vim.fn.fnamemodify(args[1], ":p")
else
  return
end
target = (vim.uv.fs_realpath(target) or target):gsub("(.)/$", "%1")

local dir = (vim.env.XDG_RUNTIME_DIR or "/tmp") .. "/nvim-sessions"
local sock = dir .. "/" .. vim.fn.sha256(target):sub(1, 12) .. ".sock"

local function is_alive()
  local ok, chan = pcall(vim.fn.sockconnect, "pipe", sock)
  if ok and chan > 0 then
    pcall(vim.fn.chanclose, chan)
    return true
  end
  return false
end

local function start_or_join()
  vim.fn.mkdir(dir, "p", 448) -- 0700

  if vim.uv.fs_stat(sock) then
    if is_alive() then
      -- This instance is not detachable, so it stops once the UI leaves.
      vim.cmd.connect(vim.fn.fnameescape(sock))
      return
    end
    vim.uv.fs_unlink(sock) -- stale socket
  end

  vim.fn.serverstart(sock)
  vim.g.session_sock = sock
  vim.cmd.cd(vim.fn.fnameescape(target))
  vim.cmd("silent detach!") -- survive a dropped terminal / ssh

  vim.api.nvim_create_autocmd("VimLeave", {
    callback = function()
      vim.uv.fs_unlink(sock)
    end,
  })

  -- Quit-all detaches instead of killing the session.
  vim.api.nvim_create_user_command("SessionQuitAll", function(o)
    if o.bang and o.args == "!" then
      vim.cmd("qall!") -- the explicit way to really kill the session
      return
    end
    if o.bang then
      vim.cmd.detach()
      return
    end
    -- Like the native check, ignore buffers that are never written (neo-tree, terminals, ...).
    for _, b in ipairs(vim.fn.getbufinfo({ bufmodified = 1 })) do
      local bt = vim.bo[b.bufnr].buftype
      if bt == "" or bt == "acwrite" then
        vim.api.nvim_err_writeln("E37: No write since last change (use :qa! to detach anyway, :qa!! to quit and discard)")
        return
      end
    end
    vim.cmd.detach()
  end, { bang = true, nargs = "?" })
  vim.api.nvim_create_user_command("SessionWriteQuitAll", function(o)
    if o.bang and o.args == "!" then
      vim.cmd("xall!")
      return
    end
    local ok, err = pcall(vim.cmd.wall)
    if not ok then
      vim.api.nvim_err_writeln(tostring(err))
      return
    end
    vim.cmd.detach()
  end, { bang = true, nargs = "?" })

  local function abbrev(names, cmd)
    for _, name in ipairs(names) do
      vim.cmd(string.format(
        [[cnoreabbrev <expr> %s (getcmdtype() ==# ':' && getcmdline() ==# '%s') ? '%s' : '%s']],
        name, name, cmd, name
      ))
    end
  end
  abbrev({ "qa", "qall", "quita", "quitall" }, "SessionQuitAll")
  abbrev({ "xa", "xall", "xitall", "wqa", "wqall", "wqall" }, "SessionWriteQuitAll")
end

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(start_or_join)
  end,
})
