# Quickstart: Check the Key Hints

## Automated check

From the config folder:

```sh
nvim --headless -i NONE +'luafile tests/key_hints.lua'
```

Expected: exit code 0 and no problems printed. For each file type in section 4.1 of spec 001 the script checks that:

- no hidden key from [data-model.md](data-model.md) is listed
- `])` and `]}` are listed in normal mode
- every `]` and `[` entry in normal, visual and operator-pending mode has a label in words
- in SQL files, `]]`, `[[`, `][`, `[]`, `]}` and `[{` name `BEGIN`, `END` or `CREATE` statements in normal and visual
  mode, and no other file type shows these labels

Then check that the config starts without errors:

```sh
nvim --headless +qa
```

Expected: no output.

## Manual check

1. Open a Python file, put the cursor inside `f(a, b)`, press `]` and wait. `)` is listed, `(` and `<` are not. Press `)`: the cursor goes to the closing bracket.
2. Do the same inside `{ }` with `}`.
3. Press `]` and wait: `b` says "Next buffer", `q` says "Next quickfix item".
4. With an empty quickfix list, press `]`, wait, then press `q`: "E42: No Errors" appears and the cursor stays.
5. Press `z` and wait: `f`, `d`, `D` and `E` are not listed.
6. In a Python file, press `v`, then `]` and wait: `]` says "Next section or function", with no mapping code.
7. Open a `.txt` file, press `]` and wait: `]` is not listed.
8. Press `]b` quickly with two buffers open: it goes to the next buffer without the popup.
9. Run `:checkhealth which-key`: no new warnings compared with before the change.
