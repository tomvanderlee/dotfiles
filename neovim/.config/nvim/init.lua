-- Set the leader before anything else: lazy.nvim resolves plugin specs
-- (including any `keys` tables) at setup time and needs it already set.
vim.g.mapleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.session")
require("config.lazy")
