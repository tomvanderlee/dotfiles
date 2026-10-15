-- IDE bridge for Claude Code (`/ide`): lets Claude see the current
-- selection, diagnostics and open files, and propose edits as diffs. It
-- sets CLAUDE_CODE_SSE_PORT for terminals started from nvim, so it must
-- start with nvim (lazy = false) before claude-code.nvim opens its terminal.
return {
  "ThorstenRhau/brygga.nvim",
  version = "*",
  lazy = false,
  opts = {},
}
