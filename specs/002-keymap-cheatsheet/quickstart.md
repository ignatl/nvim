# Quickstart: Check the Keymap Cheatsheet

Run the commands from the repo root.

## 1 Configured keymaps are on the page (FR-002, SC-001, SC-003)

```sh
nvim -l specs/002-keymap-cheatsheet/check.lua
```

Expected: `checked 57, missing 0` (57 is the count on 2026-12-26). The script stops with an error if it
can't read a `keymap.set` call.

## 2 Other keys are on the page (FR-003, FR-006, SC-002)

Compare the page with the tables in [research.md](research.md#keys-outside-the-two-keymap-files).

Expected: every key in the tables has a row, and the keys marked "Left out" have none.

## 3 The page works offline (FR-001)

```sh
grep -nE 'https?://|<script|<link|@import|url\(' docs/keymaps.html
```

Expected: no output. Then turn Wi-Fi off and run `open docs/keymaps.html`: the page looks complete.

## 4 Looking up a key (FR-004, FR-005, FR-007, SC-004)

On the open page:

- The top of the page says that `<leader>` is Space.
- Search for `definition`: the `gd` row is found, with its mode and action.
- `<leader>gh` is in both the Git and the Diff view groups, with different actions.
- `<C-h>` is shown with its angle brackets.

## 5 The editor is unaffected

```sh
nvim --headless +qa
```

```sh
~/.local/share/nvim/mason/bin/stylua --check specs/002-keymap-cheatsheet/check.lua
```

Expected: neither command prints an error.

## 6 The pre-commit hook

Turn it on once per clone:

```sh
git config core.hooksPath .githooks
```

To check it, change a `desc` in `lua/plugins/keymaps.lua`, stage the file and run:

```sh
git hook run pre-commit
```

Expected: a `missing:` line for that key and `Commit blocked: update docs/keymaps.html and stage it`.
Then undo the change and unstage the file: the same command prints nothing.
