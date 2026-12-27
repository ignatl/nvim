# Neovim config

My Neovim setup for Python, SQL and Lua on macOS. Most of the code I review in it is written by a coding agent,
so it has keys for reviewing diffs and for copying code references to paste into Claude Code.

Plugins are installed with Neovim's built-in `vim.pack`.

## Requirements

- Neovim 0.12 or newer. Reloading changed files without a key press needs 0.13
- The command-line tools and the Nerd Font listed in the [spec](specs/001-nvim-settings/spec.md#0-prerequisites)

## Install

Move your existing `~/.config/nvim` away first, then:

```sh
git clone https://github.com/ignatl/nvim.git ~/.config/nvim
nvim
```

The first start installs the plugins, parsers, language servers and formatters.

## Docs

- [Spec](specs/001-nvim-settings/spec.md): every setting and plugin, with steps to try it
- [Keymap cheatsheet](docs/keymaps.html): open it in a browser from the cloned folder. The leader key is Space

## Development

Turn on the pre-commit hook once per clone:

```sh
git config core.hooksPath .githooks
```

It checks the cheatsheet against the keymap files and runs the key hints test.

## License

[MIT](LICENSE)
