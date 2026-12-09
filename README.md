Toms Dotfiles
=============

###About
Recently I've been discovering tiling window managers and that customizeing my desktop is really cool.
This means I've got a "lot" of dotfiles I want to share across my machines and with everyone who is interested.

###How to install

1. Clone this repository and cd into it
2. Run `stow [dir]` to symlink the dotfile to your home

For the `claude` package, run `mkdir -p ~/.claude` first so stow links the files
individually instead of symlinking the whole directory (which holds runtime state).
Plugins are not tracked; they are reinstalled from `enabledPlugins` in `settings.json`.


