# Research: Fix Key Hints

Checked on 2026-12-27 with Neovim 0.13.0, which-key 3.17.0 and this config.

## Where the wrong entries come from

**Finding**: Two sources.

- which-key has its own list of built-in keys (`plugins/presets.lua`). It lists `](`, `]{`, `]<` and `[<`, which don't
  exist in Neovim, and leaves out `])` and `]}`.
- Neovim's own mappings, such as `]q`, have the command (`:cnext`) as their description. Some file type mappings have
  no description, so the popup shows their raw code.

## Which entries never work (FR-004)

**Decision**: Hide 8 keys: `](`, `]{`, `]<`, `[<`, `zf`, `zd`, `zD`, `zE`.

**How it was checked**:

- All 155 built-in entries of which-key were compared with Neovim's help tags. 7 have no tag: the 4 bracket keys above,
  and `[%`, `]%`, `g%`, which the bundled matchit plugin provides.
- `](`, `]{`, `]<` and `[<` were pressed inside matching brackets. The cursor didn't move.
- `zf`, `zd`, `zD` and `zE` fail with E350, E351 or E352, because the config sets `foldmethod` to `expr`.
- The other entries come from real mappings, or are read live (marks and registers).

**Limit**: The fold keys do work in a window with `foldmethod=manual`. In this setup that is the oil file explorer, or a
window where it is set by hand. They are hidden there too. Pressing them still works.

**Alternatives considered**: Hiding the fold keys only when `foldmethod` is `expr`. which-key decides `hidden` when the
config loads, so this needs extra code for keys that are of no use in the file explorer.

## How to hide and relabel

**Decision**: Add entries to the `spec` table in the which-key `setup()` call.

- `hidden = true` removes an entry.
- `desc` replaces the label, including one that comes from a mapping.
- `real = true` shows the entry only when the mapping exists in the current file.
- `desc` can be a function. It is used for the keys that SQL files map to something else: `]}` and `[{` jump between
  `CREATE` statements, `]]` and `[[` between `BEGIN`s, `][` and `[]` between `END`s.

**Rationale**: No new code path and no keymap change. A prototype was run on 23 file types: no entry was left
without a label in words, and `]]` labels didn't appear in file types without that mapping.

**Alternatives considered**:

- Turning off which-key's `nav` list and writing it again: more lines, and `H`, `L`, `M` would be lost with it.
- Setting the mappings again with a better `desc`: changes keymaps, which FR-006 rules out.
- The `replace.desc` option: rewrites text by pattern in every popup, so a rule for `:next` could change other labels.

## Labels for `]]` per file type

**Decision**: "Next BEGIN" in SQL files, "Next section or function" in all others. `[[`, `][` and `[]` follow the same
rule, with "END" for `][` and `[]`.

**Rationale**: `]]` goes to a heading in Markdown, a class or function in Python, a function in Vim script. One
label covers them. In SQL it goes to a `BEGIN`, which is neither, and the function for `]}` and `[{` already picks a
label for SQL files.

**Alternatives considered**: A label for every file type. More code for a small gain.

## Test

**Decision**: One script, `tests/key_hints.lua`, that opens an empty buffer per file type, reads which-key's entries and
exits with an error code on a problem.

**Rationale**: which-key updates and Neovim updates can bring new entries. The script runs the real config, without a
test framework.

**Note**: which-key finishes loading after startup, so the script must wait before it reads the entries.
