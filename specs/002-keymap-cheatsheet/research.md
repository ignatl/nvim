# Research: Keymap Cheatsheet

## Written by hand or generated

**Decision**: Written by hand.

**Rationale**: Neovim can report the 57 configured keymaps, but not the task groups or which built-in
and plugin default keys spec 001 names. A generator would still need those lists by hand.

**Alternatives considered**: A Lua script that reads `nvim_get_keymap()`. It also returns keys that are
out of scope (matchit, `]q`, `<Plug>` entries) and misses keys local to a plugin's buffer.

## How the page is checked against the config

**Decision**: A Lua script, `check.lua` in this folder, run with `nvim -l`. It reads every `keymap.set` call
in the two keymap files and prints each row missing from the page.

**Rationale**: Constitution IV puts all global keymaps in those two files, each with a `desc`. On
2026-12-26 the script read all 57 calls. Lua is already this repo's language.

**Alternatives considered**: Checking by eye only. Too easy to miss a row among 57.

## Appearance

**Decision**: Inline CSS, system fonts, light and dark colors from the system setting, groups in
columns that wrap to the window width.

**Rationale**: Works offline (FR-001) and shows many groups at once (SC-004).

## Keys outside the two keymap files

Sources: the plugin's `setup()` call, the installed plugin's `config.lua` for defaults, and spec 001.

### Built-in keys

| Key | Mode | Action | Spec 001 |
|-----|------|--------|----------|
| `u` | normal | Undo, including a reload from disk | 1.4, 7.2 |
| `zc` / `zo` | normal | Close / open fold | 1.5 |
| `zM` / `zR` | normal | Close / open all folds | 1.5 |
| `]b` / `[b` | normal | Next / previous buffer | 2.3 |
| `]]` / `[[` | normal | Next / previous function or class in Python | 2.6 |
| `<C-w>d` | normal | Show the full problem message | 5.2 |
| `K` | normal | Docs under the cursor | 5.7 |
| `<C-s>` | insert | Function parameters | 5.7 |
| `]d` / `[d` | normal | Next / previous problem, shown in a float | 5.7 |
| `gra` | normal, visual | Code actions | 5.7 |
| `grn` | normal | Rename a symbol everywhere | 5.7 |
| `<C-o>` | normal | Go back after a jump | 5.7 |

`Enter` also moves expanded command output into the pager (1.6).

### Completion menu (`lua/plugins/completion.lua`)

| Key | Mode | Action |
|-----|------|--------|
| `<Tab>` | insert | Accept the selected item, or go to the next snippet placeholder |
| `<C-n>` | insert, command | Next item, or open the menu |
| `<C-p>` | insert, command | Previous item |
| `<C-e>` | insert, command | Close the menu |
| `<Tab>` | command | Accept the selected or first item, or open the menu |
| `<CR>` | insert | New line, never accepts an item |

### Pairs (`lua/plugins/editing.lua`)

| Key | Mode | Action |
|-----|------|--------|
| `(` `[` `{` `"` `'` `` ` `` | insert | Add the closing half too |
| `)` `]` `}` | insert | Move over an existing closing bracket |
| `<BS>` | insert | Delete both halves of an empty pair |
| `<CR>` | insert | Put the closing bracket on its own line |

### File explorer (`lua/plugins/explorer.lua`)

| Key | Mode | Action |
|-----|------|--------|
| `<CR>` | normal | Open the file or directory |
| `-` | normal | Go to the parent directory |
| `q` | normal | Close the explorer |

Left out: oil's own `<C-h>` and `<C-l>` are turned off. Its other defaults aren't named in spec 001.

### Diff view (`lua/plugins/git.lua`)

| Key | Mode | Action |
|-----|------|--------|
| `]c` / `[c` | normal | Next / previous hunk |
| `]f` / `[f` | normal | Next / previous file |
| `<leader>gh` | normal | Stage hunk |
| `<leader>gu` | normal | Unstage hunk |
| `<leader>gr` | normal | Discard hunk |
| `<leader>ge` | normal | Show or hide the file tree |
| `-` | normal | Stage or unstage file |
| `gc` | normal | Show or hide unchanged code |
| `g?` | normal | Help |
| `q` | normal | Close the diff view |

Left out: `focus_explorer` is turned off, and the plugin defaults `<leader>b` and `<leader>hs` are replaced.

### Lazygit (`lua/plugins/snacks.lua`)

| Key | Mode | Action |
|-----|------|--------|
| `e` | terminal | Open the file in the window lazygit was started from |
| `<Esc>` | terminal | Go back inside lazygit |
| `q` | terminal | Close lazygit |

## Where spec 001 and the config differ

Spec 001 section 5.1 "Try it" says `]]` jumps between occurrences. The config and section 2.6 use `]w`
for that, so the page follows them.
