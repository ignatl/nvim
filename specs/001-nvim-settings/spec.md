# Neovim Config Spec 

## 0 Prerequisites

### 0.1 Neovim

- Neovim 0.12 or newer.
    - The config relies on built-ins that landed in 0.12: vim.pack, vim.lsp.enable, and the ui2 message UI.
    - Reloading changed files without a key press (7.2) needs 0.13.

### 0.2 CLI tools

| Tool | Why |
| - | - |
|git|`vim.pack` clones plugins with it|
|tree-sitter CLI + C compiler|nvim-treesitter's main branch builds parsers locally|
|curl and tar|Parser and blink.cmp binary downloads|
|Python 3 with pip|Mason installs `basedpyright` from PyPI|
|ripgrep and fd|Back the text search and the file finder|
|lazygit and git-delta|The git UI and its diff renderer|

### 0.3 Font

- A Nerd Font. I use PlemolJP Console NF.
    - Icons appear in the tabline, statusline, completion menu, and file explorer, so a plain font shows boxes.

### 0.4 Git

- The config folder is a git repository.
- `nvim-pack-lock.json` is committed, so plugin updates show up in git.

## 1 Foundation

### 1.0 Start a session

I started by telling the agent where the spec lives:

```
@specs/001-nvim-settings/spec.md Implement <part name>.
```

### 1.1 Layout

- `~/.config/nvim`: the config root folder
    - `init.lua` enables `vim.loader` for faster startup, then loads modules in this order:
        1. `config.options`, `config.keymaps`, `config.autocmds`, `config.commands`
        2. `plugins`
    - `lua/`: my config lives here
        - `utils/`: shared helpers
            - `init.lua`: returns a table of helper modules, empty for now.
                - Later steps add modules like `utils/editor.lua`, exposed as editor.
        - `config/`: plain Neovim settings, one file per name above
        - `plugins/`
- `init.lua`: installs every plugin in one `vim.pack.add` call, then requires each group file
- Each plugin group gets its own file next to it (e.g. `ui.lua`), which configures its plugins with `require("<plugin>").setup({ ... })`.
- `keymaps.lua`: every keymap that uses a plugin, required last so all plugins are set up first. Group files hold no keymaps.

### 1.2 Leader and basics

- Leader and local leader: **Space**
- Mouse: **off**, keyboard only
- Clipboard: `unnamedplus`
- Indent: **4 spaces**
    - `tabstop`, `shiftwidth`, `softtabstop`: **4**
    - `expandtab`, `smartindent`: **on**

### 1.3 Look of the buffer

- Line numbers: hybrid (`number` and `relativenumber` on)
- `cursorline`: on
- `colorcolumn`: **120**
- Line wrap: off
- `scrolloff`: **15% of the window height**, recalculated when the window is resized or changed
- `sidescrolloff`: 8
- `signcolumn`: always on, so text doesn't shift when git or diagnostic signs appear
- `cmdheight`: 0, with one global statusline (`laststatus` 3), to save vertical space
- Floating windows: rounded borders (`winborder`)
- Popup menu: `pumheight` 10, `pumblend` 10
- Matching brackets: brief flash (`showmatch` on, `matchtime` 2)
- `title`: on, so the terminal tab shows the file name
- Empty areas in diffs: filled with `╱`

### 1.4 Search, files, undo

- Search: `ignorecase` and `smartcase` on, so case matters only when I type a capital letter
- `path`: add `**`, so `:find` looks in subfolders
- Command-line completion:
    - `wildmode`: `longest,list`
    - `wildignore`: `*/.venv/*`, `*/__pycache__/*`, `*/node_modules/*`, `*.pyc`, `*.o`
- `swapfile` and `writebackup`: off
- `undofile`: on, stored in `~/.cache/nvim/undodir`, so I can undo after reopening a file
- Timing: `updatetime` 300, `timeoutlen` 500, `ttimeoutlen` 0
- `<Esc>` in normal mode clears search highlighting

**Try it:**
- In `init.lua`, search `/config`, then `/Config`: the second finds nothing
- Run `:find opt<Tab>`: it completes to `options.lua`
- Edit a file, run `:wq`, reopen it and press `u`: the edit is undone
- Search for a word, then press `<Esc>`: the highlight disappears, and `n` still jumps to the next match

### 1.5 Splits and folds

- New splits open below and to the right.
- Folds come from Treesitter, with `foldlevel` 99.
  - Everything starts unfolded, and folds can still be closed by syntax.
  - Folds are computed right after the file type is set. This avoids "Index out of bounds" errors on edits, a Neovim bug (neovim/neovim#42305). `tests/folds.lua` checks it.
    - The pre-commit hook runs it when `nvim-pack-lock.json`, `lua/config/options.lua`, `lua/plugins/syntax.lua` or the test itself is staged, and blocks the commit if it fails

**Try it:**
- `:split`, `:vsplit`
- `:e $VIMRUNTIME/lua/vim/keymap.lua`, then `zc` / `zo` inside a function
- `zM` / `zR`

### 1.6 Messages

- Neovim's experimental **ui2** handles messages. Turn it on at the end of `config/options.lua`.
- Short messages: popup in the corner, up to 30% of the screen height, gone after 5 seconds
- Long output (errors, `:ls`, `:verbose`, shell commands, progress): scrollable pager, up to half the screen
- Search count, search pattern, completion, the `:` completion list and confirm prompts: stay in the command line
- Output of a command I type: always goes to the command line
  - It expands over the bottom of the screen until the next key
  - `Enter` moves it into the pager
- `tiny-cmdline.nvim`: shows the `:` command line as a floating box, centered, 20% from the top. Set it up in `plugins/ui.lua`.
  - With `cmdheight` 0 the command line needs a place to appear

**Try it:**
- `:echo "hi"`
- `:lua print("hi")`
- `:foo`
- `:!ls`
- `:verbose set ts?`

### 1.7 Autocmds

- Yanked text flashes briefly
- Only the active window shows the cursorline
- `scrolloff` is recalculated to 15% of the window height, rounded down, when a window is entered or resized

**Try it:**
- Press `yy`: the line flashes
- Run `:vsplit` and switch windows: the cursorline follows the active one
- Run `:echo winheight(0)`, then `:set scrolloff?`: the second number is 15% of the first

### 1.8 Core keymaps

Don't override built-in normal-mode keys unless listed here.

- `x`: delete a character without copying (normal mode only, so `x` in visual mode still cuts)
- `<leader>d`: delete without copying (normal and visual)
- `<leader>p`: paste the last yanked text, even after a delete (normal and visual)
  - Yanked text stays safe while I edit around it
- `<C-h>`, `<C-j>`, `<C-k>`, `<C-l>`: move to the window left, below, above, right
- `<leader>o` / `<leader>O`: open a line below / above without continuing a comment

**Try it:**
- `yiw` on a word, `x` on any character, then `p`: the word is pasted
- `yiw` on a word, `dd` on another line, then `<leader>p`: the word is pasted
- `yiw` on a word, `<leader>dd` on another line, then `p`: the word is pasted
- `:vsplit`, then `<C-h>` and `<C-l>`: the cursor moves between windows
- `<leader>o` on a comment line: the new line has no comment prefix
- `<Esc><Esc>` in a terminal: go back to normal mode

### 1.9 Close buffers

- `<leader>bd`: close the current buffer and keep the window layout
  - Ask first if it has unsaved changes
- `<leader>bh`: close every buffer that isn't visible in a window
  - Keep buffers with unsaved changes and running terminals
  - Show how many buffers were closed
  - After reviewing agent changes, many files stay open in the background

**Try it:**
- `:vsplit`, then `<leader>bd`: the file is closed, both windows stay
- Edit a file without saving, then `<leader>bd`: Neovim asks what to do
- Open three files with `:e`, then press `<leader>bh`: only the current file stays in the tabline
- Edit a file without saving, switch to another with `:e`, then press `<leader>bh`: the unsaved file stays in the tabline

## 2 Look & feel

### 2.1 Colorscheme

- solarized-osaka, vivid style, transparent background.
    - The terminal's blur shows through, and the palette matches the Ghostty theme.

### 2.2 Icons

- mini.icons, also mocking nvim-web-devicons.
    - One icon source for every plugin.

### 2.3 Tabline

A custom tabline in utils/tabline.lua, with no plugin.

- Shows open buffers, not Vim tabs. Always visible.
- One entry per listed buffer, in the order they were opened: file name with its icon, padded with 3 spaces, between slanted separators
- "Active" is the buffer in the current window
- If the entries don't fit, scroll so that the active one stays visible
- Two files with the same name also show their parent folder: `config/init.lua`, `plugins/init.lua`
- `]b` / `[b` (built-in) go to the next / previous buffer

- Colors from the solarized-osaka palette:
    - Active tab: bold base4 text on yellow
    - Inactive tab: base0 on base02
    - The icon takes the tab's text color.
    - The separators take the tab's color on a transparent background, and so does the empty area after the last tab.
- Names longer than 20 characters are cut to 17 plus ….
- Unsaved tabs show [+] before the icon.
- Terminals show [Terminal] and empty buffers [No Name], with no icon.

**Try it:**
- One file open: the tabline shows one entry
- `:e` three files: three entries appear, the current one is yellow
- `]b` / `[b`: the yellow entry moves
- `<leader>bd`: only the visible buffers remain
- `:tabe init.lua`: the tab shows the file name with the Lua icon
- `:tabe a_very_long_file_name_here.lua`: the tab shows `a_very_long_file_…`
- Edit a file without saving: `[+]` appears before the icon
- `:tabnew | terminal`: the tab shows `[Terminal]` without an icon
- `:vsplit README.md` in a tab, then switch windows: the tab name follows the active window

### 2.4 Statusline

- **lualine**, one global bar, theme `auto`

| Section | Shows |
| - | - |
| a | Mode |
| b | Git branch |
| c | Project root name (only when it differs from the current directory), filetype icon, file path |
| x | Macro recording register, diagnostics, git diff counts |
| y | Progress through the file |
| z | line:column |

- File path is relative to the project root. Long paths are shortened in the middle, the file name is always full.
- Project root: the nearest parent folder with `.git`, `pyproject.toml`, `package.json` or `Makefile`
- Refresh on cursor move and when macro recording starts or stops
  - The recording indicator replaces the message from the hidden command line

**Try it:**
- Press `i`, then `<Esc>`, then `v`: section a shows the mode
- `:cd ~`, then open a file from the config: the project root name appears before the path
- `qa`: the bar shows recording to register `a`. Press `q`: the indicator disappears
- Change a line in a file tracked by git and save: the diff counts appear
- `:vsplit`: there is still only one bar

### 2.5 Window labels

- incline.nvim shows a filename tag with an icon in the top-right corner of each window, plus [+] when unsaved.
    - With a single global statusline, each split still needs to say which file it holds.
- The tag hides when the cursor reaches its line.

### 2.6 Snacks
snacks.nvim provides the notifier, indent guides, statuscolumn, and word highlighting.
Later steps turn on more of it, like the picker and the lazygit integration.

- `]w` / `[w` jump between occurrences of the word under the cursor
    - `]]` / `[[` keep their built-in meaning: next / previous function or class in Python
    - It needs a language server, so it works after step 5.1.
- Smooth scroll is off.
    - Scrolling should feel instant.

## 3 Navigating

### 3.1 Picker

The **snacks.nvim** picker.

| Key | Action |
| - | - |
| `<leader>ff` | Find files, including hidden ones |
| `<leader>fg` | Live grep, including hidden files |
| `<leader>fr` | Reopen the last picker |
| `<leader>fb` | List open buffers. If the buffer is already visible in a window, jump to that window |
| `<leader>fd` | List diagnostics |
| `<leader>fn` | Notification history |
| `<leader>fh` | List git hunks |

- Hidden files are included because dotfiles like `.github/` and `.env.example` are part of real projects.
- Skip `.git/` and everything in `.gitignore`.

**Try it:**
- `<leader>ff`, type `gitig`: `.gitignore` is in the list
- `<leader>fg`, type `scrolloff`: matches show with a preview, `Enter` opens the file at that line
- Close the picker, then `<leader>fr`: it reopens with the same query
- `:vsplit`, open another file there, then pick the first file with `<leader>fb`: the cursor jumps to its window
- Change a line in a tracked file and save, then `<leader>fh`: the change is listed

### 3.2 File explorer

**oil.nvim** replaces netrw and shows hidden files.

- A directory is a buffer: I rename, move and delete files by editing text, then `:w` applies it.
- Columns: icon, permissions, size, modified time
- Deleted files go to the macOS Trash
- Renaming a file asks the language server to update imports, and those edits are saved automatically

| Key | Action |
| - | - |
| `<leader>e` | Open oil in a centered float with a live preview: up to 200 columns wide, rounded corners |
| `Enter` | Open the file or directory |
| `-` | Go to the parent directory |
| `q` | Close oil |

- Turn off oil's own `<C-h>` and `<C-l>`, so the window keys from 1.8 keep working

**Try it:** in a test folder
- `<leader>e`: the float opens, and moving the cursor changes the preview
- `o`, type `test.txt`, `<Esc>`, `:w`, confirm: the file is created
- Change the name in its line, then `:w`: the file is renamed
- `dd` on its line, then `:w`: the file is gone and is in the Trash
- `-` goes up one directory, `q` closes the float

### 3.3 Keymap hints

- **which-key.nvim** shows a popup with the possible next keys after I pause on a prefix
- Name the groups: `<leader>f` is "find", `<leader>b` is "buffers"
- Every keymap in this config has a `desc`
- Keys that never work in a normal file are hidden: `](`, `]{`, `]<`, `[<` don't exist in Neovim, and `zf`, `zd`, `zD`, `zE` fail because folds come from Treesitter (1.5)
- Every `]` and `[` key has a label in words, not a command name like `:cnext`
    - In SQL files the labels name what the keys jump to there: `BEGIN`, `END` and `CREATE` statements
- A key with nothing to act on at the moment stays listed, and Neovim's own message says why nothing happened
- `tests/key_hints.lua` checks the popup entries in every file type from 4.1
    - The pre-commit hook runs it when `nvim-pack-lock.json`, `lua/plugins/ui.lua` or the test itself is staged, and blocks the commit if it fails
    - I run it by hand after updating Neovim itself, because that changes no file in the repo

**Try it:**
- Press `<leader>` and wait: a popup lists the next keys with descriptions
- Press `<leader>f` and wait: the picker keys from 3.1 are listed
- `<leader>fk`, type `window`: the `<C-h>`–`<C-l>` keymaps are in the list
- Put the cursor inside `f(a, b)`, press `]` and wait: `)` is listed and `(` isn't. `)` goes to the closing bracket
- Press `z` and wait: `f`, `d`, `D` and `E` aren't listed
- Press `]` and wait: `b` says "Next buffer"
- In a SQL file, press `]` and wait: `]` says "Next BEGIN", `[` says "Next END" and `}` says "Next CREATE statement"
- With an empty quickfix list, press `]`, wait, then `q`: "E42: No Errors" appears
- `nvim --headless -i NONE +'luafile tests/key_hints.lua'` in the config folder: no output

## 4 Syntax

### 4.1 Treesitter

**nvim-treesitter**, `main` branch

- Install these parsers if missing:
    - Main: `python`, `sql`, `lua`, `bash`
    - Config and data: `json`, `yaml`, `toml`, `csv`, `dockerfile`, `make`
    - Text: `markdown`, `markdown_inline`, `vim`, `vimdoc`, `query`, `regex`
    - Git: `diff`, `gitcommit`, `git_rebase`, `gitignore`
    - Web: `html`, `css`, `javascript`, `typescript`
- Start highlighting for every file type that has a parser
- Use Treesitter indentation too, except in Python, which keeps Neovim's built-in indentation
- Run `:TSUpdate` when the plugin changes (`PackChanged`), so parsers match the plugin version
- Set `vim.g.python_indent` to match `ruff format`: 4 spaces inside brackets, and the closing bracket at the level of the line that opened it

**Try it:**
- `:checkhealth nvim-treesitter`: no errors
- Open a `.py` file, run `:InspectTree`: the syntax tree opens
- In a Python file, `zc` inside a function: it folds
- In Python, type `def f():` and press `Enter`: the next line is indented by 4 spaces
- Open a `.md` file with a Python code block: the code inside is highlighted
- In Python, type `print(` and press `Enter`: the cursor is indented by 4 spaces, and `)` is at the start of the line

### 4.2 Small highlights

- **todo-comments.nvim** with default settings: highlights `TODO:`, `FIXME:` and similar keywords in comments
- `<leader>ft`: list all of them in the project with the snacks picker

**Try it:**
- In a Python file, write `# TODO: test` and `# FIXME: test`: they get different colors
- `x = "TODO: test"`: not highlighted, because it isn't a comment
- `<leader>ft`: both comments are in the list

## 5 Code smarts

### 5.1 Language servers

- **Mason** and **mason-tool-installer** install missing tools on start and never auto-update them
- Servers:
    - `basedpyright`: Python types, completion, go to definition
    - `ruff`: Python linting and quick fixes
    - `lua-language-server`: this config
- Formatters: `stylua`, `shfmt`. Python is formatted by `ruff`
- Don't add tools that Mason installs through npm, so that Node.js is not needed
- **nvim-lspconfig** supplies default settings, servers are turned on with `vim.lsp.enable`
- Python servers use the project's `.venv` when there is one
- Every server is told when a file is renamed (`willRename` / `didRename`), so imports can be updated

**Try it:**
- `:Mason`: all five tools are installed
- Open a Python file in a project, run `:checkhealth vim.lsp`: `basedpyright` and `ruff` are attached
- `import os` without using it: a warning appears
- `x: int = "a"`: a type error appears
- Import a package installed only in `.venv`: no "could not be resolved" error
- Put the cursor on a variable used several times: all uses are highlighted, `]w` jumps to the next one

### 5.2 Diagnostics look

- Problems are underlined, sorted by severity, and don't update while I type
- The message is shown at the end of the line with a `●` prefix
- The source name (`ruff`, `basedpyright`) is shown when the buffer has diagnostics from more than one source
- The gutter icon comes from the shared icon set. If a line has several problems, it shows the most severe one
- The float with the full message (`<C-w>d`) always shows the source and the rule code, for example `F401`

**Try it:**
- In a Python file, type `x: int = "a"`: nothing changes until `<Esc>`, then the value is underlined, and the message and an error icon appear
- Add `import os` without using it: messages now start with their source
- `<C-w>d` on the import: the float shows the source and the rule code

### 5.3 Per-server settings

Per-server settings go in `after/lsp/<name>.lua`. Neovim merges them automatically. Move the existing `lua_ls` settings there from `plugins/lsp.lua`.

- `basedpyright`:
    - Keep the default strict mode (`recommended`)
    - Turn off one rule: `reportImplicitStringConcatenation`
        - Two strings in a row is my normal way to split a long string
    - Import sorting is off, `ruff` does it
- `ruff`:
    - Uses the project's own config, no rules are set here
    - Hover is off, so `K` shows only the types and docs from `basedpyright`
- `lua_ls`:
    - Knows the Neovim runtime and the `Snacks` and `MiniIcons` globals

**Try it:** in a Python file
- `raise ValueError(f"a" f"b")`: no warning about string concatenation
- `print(undefined_name)`: an error appears
- `x: int = "a"`: a type error from basedpyright
- `K` on a function: its signature and docs appear

### 5.4 Completion

**blink.cmp**, version 1, using its prebuilt binary

- The menu opens as I type. Sources: language server, file paths, snippets, words from open buffers
- Every language server from 5.1 gets blink.cmp's completion capabilities
- The first item is preselected
- Keys:

| Key | Action |
| - | - |
| `Tab` | Accept the selected item. Inside a snippet, go to the next placeholder |
| `<C-n>` / `<C-p>` | Next / previous item. `<C-n>` opens the menu if it's closed |
| `<C-e>` | Close the menu |
| `Enter` | Always a new line, never accepts |

- Accepting a function adds brackets
- Documentation for the selected item appears after 200 ms
- Menu items are colored by Treesitter and use icons from the shared icon set
- Ghost text is off
- Command line: the menu opens automatically only for `:` commands, and nothing is preselected
    - It replaces the `wildmode` list from 1.4

**Try it:** in a Python file
- `import os`, then `os.pa`: the menu shows `path` with documentation, `Tab` accepts it
- `os.getc`, then `Tab`: `os.getcwd()` with brackets
- Type a word so the menu opens, then `Enter`: a new line, nothing is accepted
- `"./` inside a string: file names are suggested
- `:che`: the menu suggests `checkhealth`, `Enter` runs exactly what I typed

### 5.5 Pairs

- **mini.pairs** with default settings, in insert mode only
- Three quotes in a row (`"""` in Python, three backticks in Markdown) don't get an extra fourth one
    - By default the third quote opens a new pair, which breaks docstrings and code blocks

**Try it:**
- `print(`: `)` appears, and typing `)` moves over it instead of adding a second one
- `(`, then `<BS>`: both brackets are deleted
- `f(`, then `Enter`: the closing bracket goes to its own line
- In Python, type `"""`: exactly three quotes
- Type `don't`: no extra quote
- `/print(`: the search has no closing bracket

### 5.6 Formatting

**conform.nvim** formats on save, with a 1000 ms timeout

| File type | Formatter |
| - | - |
| python | `ruff format` |
| lua | `stylua` |
| sh, bash (not zsh) | `shfmt` |

- Python is formatted only when the project configures ruff: `[tool.ruff]` in `pyproject.toml`, `ruff.toml` or `.ruff.toml`
    - Otherwise one save would rewrite a whole file in someone else's style
- Other file types fall back to the language server. Python doesn't, because the ruff server would skip the rule above
- Saving never sorts or removes imports. I do that with a code action
- Indentation is 4 spaces everywhere, unless the project has its own config
    - Add `.stylua.toml` with 4 spaces to this repo: by default `stylua` uses tabs
- `:ToggleFormatter` turns format on save off or back on for the current buffer and shows a notification
    - The command is defined in `config/commands.lua`

**Try it:**
- In a project with a ruff config, write `x=1` and save: it becomes `x = 1`
- In a folder without a ruff config, do the same: nothing changes
- In this config's `init.lua`, break an indent and save: it's back to 4 spaces, no tabs
- `:ToggleFormatter`, write `x=1` and save: nothing changes. Run it again: formatting works
- `:ConformInfo`: shows the formatter for the current file

### 5.7 LSP keymaps

Keep Neovim's built-in LSP keys. Where several results are possible, show them in the snacks picker with a preview. If there is only one result, jump to it.

| Key | Action |
| - | - |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `grr` | List references |
| `grt` | Go to type definition |
| `gri` | Go to implementation |
| `grc` | List functions that call this one |
| `gO` | List functions and classes in the file |
| `K` | Docs under the cursor |
| `<C-s>` (insert) | Function parameters |
| `]d` / `[d` | Next / previous problem, and show it in a float |
| `gra` | Code actions |
| `grn` | Rename a symbol everywhere |
| `<leader>ci` | Sort imports with ruff |
| `<leader>cf` | Format now, a file or a selection, even without a ruff config in the project |
| `<leader>cl` | Show LSP info (`:checkhealth vim.lsp`) |

- `<C-o>` goes back after any jump
- Files are renamed in oil (3.2), so there is no separate key
- Name the which-key groups: `<leader>c` is "code", `gr` is "LSP"

**Try it:** in a Python project
- `gd` on a function imported from another file: that file opens, `<C-o>` returns
- `grr` on a function used in several files: the picker lists all uses
- `grn` on a variable: all uses change
- `import os` without using it, then `]d`: the float opens, `gra` offers to remove the import
- `gO`: the list of functions, `Enter` jumps to one
- Press `gr` and wait: which-key shows the LSP keys

# 6 Git

I mostly review code written by an agent, so this section matters most.

### 6.1 Signs, hunks and blame

**gitsigns.nvim** with default signs. A hunk is a block of changed lines that sit together.

| Key | Action |
| - | - |
| `]c` / `[c` | Next / previous hunk |
| `<leader>gp` | Show the old version of the hunk inline |
| `<leader>gh` | Stage the hunk, or unstage it if it's staged (normal and visual) |
| `<leader>gr` | Discard the hunk (normal and visual) |
| `<leader>gs` | Stage the whole file, or unstage it if nothing is left to stage |
| `<leader>gb` | Blame the current line |
| `<leader>gB` | Blame the whole file |
| `<leader>go` | Open the file as it was at the commit that last changed this line, in a new tab |

- In diff mode `]c` / `[c` keep their built-in meaning
- In visual mode `<leader>gh` and `<leader>gr` work on the selected lines only
- Name the which-key group: `<leader>g` is "git"

**Try it:** in a file tracked by git
- Change two separate lines: signs appear in the gutter, `]c` jumps between them
- `<leader>gp` on a changed line: the old text appears
- `<leader>gh`, then `git diff --staged` in the terminal: only that hunk is staged. `<leader>gh` again unstages it
- `<leader>gr` on the other hunk: the change is gone, `u` brings it back
- `<leader>gb`: author, date and commit message of the line
- `<leader>go`: the old version opens in a new tab, `:tabclose` closes it

### 6.2 Diff view

**codediff.nvim** for side-by-side diffs and history. I use it when the agent changed many files.

| Key | Action |
| - | - |
| `<leader>gd` | Open or close the diff of all uncommitted changes |
| `<leader>gm` | Everything this branch changed since it left the main branch (merge base) |
| `<leader>gf` | History of the current file |
| `<leader>gl` | History of the repo |

- Explorer: tree view, 50 columns wide, with `+`/`-` line counts. It opens a file as the cursor moves
- Compact mode: only the changes plus 8 lines of context, folds are synced across panes
- Detect the main branch name (`main` or `master`), don't hardcode it
- Inside the diff view, use the same keys as in 6.1:
    - `<leader>gh` stages the hunk, `<leader>gu` unstages it, `<leader>gr` discards it
    - The explorer is toggled with `<leader>ge`, because the plugin's default `<leader>b` and `<leader>e` clash with my keys
    - Keep the other defaults: `]c` / `[c` for hunks, `]f` / `[f` for files, `-` to stage a file, `gc` for compact mode, `g?` for help, `q` to close

**Try it:** in a repo with changes in several files
- `<leader>gd`: the file tree and two panes open, moving through the tree changes the diff
- `]c` goes through hunks, `]f` opens the next file
- `<leader>gh` on a hunk, then `git diff --staged` in the terminal: only that hunk is staged
- `gc`: the unchanged code appears, `gc` again hides it
- On a branch with commits, `<leader>gm`: the committed changes are shown too
- `<leader>gf`: the list of commits that changed this file
- `q`: the view closes, my windows are as before

### 6.3 Lazygit

- `<leader>gg` opens lazygit in a float with snacks.nvim, using the colors of the current colorscheme
- Pressing `e` on a file quits lazygit and opens the file in the window I came from
    - No new Vim tab and no Neovim inside Neovim
    - Outside Neovim, `e` just runs `nvim <file>`
    - The edit command must work in my shell, zsh
- `<Esc>` goes straight to lazygit without a delay
    - The `<Esc><Esc>` mapping from 1.8 must not apply here, lazygit uses `<Esc>` to go back
- Lazygit's own settings go in its `config.yml`, outside this repo. `lazygit -cd` prints the folder. Keep the settings that are already there:
    - Diffs are rendered by `delta`, dark, with the Solarized syntax theme and no paging
    - Mouse is off
    - Auto-fetch is off

**Try it:** in a repo with changes
- `<leader>gg`: the float opens with the colors of the editor
- Select a file: the diff has syntax highlighting from delta
- `:vsplit`, go to the right window, `<leader>gg`, then `e` on a file: it opens in the right window
- `<leader>gg`, open a file's diff with `Enter`, then `<Esc>`: goes back at once
- `q`: lazygit closes

### 6.4 Links

Use snacks.nvim (`gitbrowse`), no extra plugin.

| Key | Action |
| - | - |
| `<leader>gy` | Copy a link to the current line or the selected lines (normal and visual) |
| `<leader>gx` | Open the same link in the browser |

- Links point to the exact commit, not to a branch, so they still show the same code later
- Warn me if the commit isn't pushed yet, because the link won't open

**Try it:** in a pushed repo
- `<leader>gy`, then paste into the browser: the file opens at that line
- Select several lines, `<leader>gy`: the link covers the whole range
- Make a commit without pushing, then `<leader>gy`: a warning appears

## 7 Agentic coding

Claude Code runs in another cmux pane. These helpers pass context to it from Neovim.

### 7.1 Copy context for the agent

| Key | Copies | Example |
| - | - | - |
| `<leader>yf` | Path from the project root with the line number | `src/app.py#L12` |
| `<leader>yp` | Absolute path with the line number | `/Users/me/project/src/app.py#L12` |
| `<leader>yc` (visual) | The selected code as a Markdown code block, with the path and lines above it | |
| `<leader>yd` | Problems on the current line: path, message, source and rule code | `src/app.py#L12: "os" imported but unused (Ruff F401)` |

- In visual mode `<leader>yf` and `<leader>yp` copy a range: `src/app.py#L12-L20`
- The project root is found the same way as in the statusline (2.4)
    - Claude Code is started from the project root, so the path works there even if Neovim was opened elsewhere
- The copied text is shown in a notification
- If there is nothing to copy (a buffer without a file, a line without problems), show a warning and leave the clipboard alone
- Name the which-key group: `<leader>y` is "copy for agent"

**Try it:**
- `<leader>yf`, then paste into Claude Code: it reads that line
- Select three lines, `<leader>yf`: the path ends with a range
- Select a function, `<leader>yc`, then paste: the path, then a code block marked `python`
- On a line with a problem, `<leader>yd`: the text has the path and the rule code
- On a line without problems, `<leader>yd`: a warning, and the clipboard is unchanged

### 7.2 Files changed by the agent

- A file changed on disk is reloaded in Neovim by itself, without a key press
    - Built into Neovim 0.13 (`autoread`), so don't add a plugin or a timer
- The reload can be undone with `u`
- If I have unsaved changes in that file, never overwrite them silently

**Try it:**
- Open a file, ask Claude Code to change it: the new text and the git signs appear by themselves
- `u`: the old text is back
- Edit a file without saving, then change it from the terminal: my text is still there, and Neovim tells me about the conflict
