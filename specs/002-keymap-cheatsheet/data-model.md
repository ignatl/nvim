# Data Model: Keymap Cheatsheet

The page has no stored data. This is the structure of its content.

## Group

| Field | Rule |
|-------|------|
| Title | A task ("Git") or, for keys that work in one UI only, the name of that UI ("Diff view") |
| Note | Optional. States when the keys work, for example only with a language server attached |
| Rows | One or more keymaps |

Groups, in page order: Editing, Windows and buffers, Find, Code, Git, Copy for agent, Folds and
messages, Completion menu, Pairs, File explorer, Diff view, Lazygit, Terminal.

## Keymap row

| Field | Rule |
|-------|------|
| Key | Neovim notation, with `<`, `>` and `&` escaped for HTML |
| Modes | One or more of `normal`, `visual`, `insert`, `command`, `terminal`, separated by `, ` |
| Action | For a key from the two keymap files, exactly its `desc` |

- Each row is on one line in this format, which the check in quickstart.md relies on:

```html
<tr><td><kbd>&lt;leader&gt;gh</kbd></td><td>normal</td><td>Stage or unstage hunk</td></tr>
```

- A key with a different action per mode has one row per action.
- Two keys written as a pair in research.md (`]b` / `[b`) get a row each.
- A key, mode and group combination appears once.
