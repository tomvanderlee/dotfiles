# Global instructions

## File editing
- Edit the content of files (source code, config, docs, scripts, etc.) only with Claude's own file tools (Read, Write, Edit), so the user can review the diffs. Do not change file contents with `sed`, `awk`, `perl`, `python`, `tee`, `echo >`/`cat <<EOF >` redirects, `patch`, or similar.
- Shell commands are fine, without hesitation, for:
  - Moving, renaming and copying files and directories (`mv`, `cp`, `mkdir`, `git mv`).
  - Deleting files and directories (`rm`).
  - Very large mechanical edits of non-code data, such as adding a column to every line of a CSV. Use `sed`/`awk` for these.
  - Read-only work: listing, searching, running tests and builds.
- Ask the user first before:
  - Deleting anything that was not created in this session.
  - Any bulk in-place edit with a shell tool.
- Bulk edits of source code (e.g. renaming a symbol across many files) still go through Edit/Write. If one seems impractical, ask the user.
- Never refuse a move, copy or delete because of the editing rule. It only covers changing file contents.

## Code comments
- Comment only what the code cannot show: the reason behind a non-obvious choice, a workaround, a surprising ordering, or the meaning of a magic value. Example: `sys.exit(130)  # 128 + SIGINT (2)` is good; `# Retry once` above a retry call is not.
- Keep comments concise. Do not restate what the code already says, including an enclosing `except` clause, function name or variable name.
- Do not write comments about the task or history (e.g. `# added for ticket X`, `# changed from Y`). That belongs in the commit message.
- Leave existing comments alone unless your change makes them wrong; then update or remove them.
- When unsure, leave the comment out.
