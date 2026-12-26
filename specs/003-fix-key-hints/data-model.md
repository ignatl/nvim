# Data Model: Fix Key Hints

There is no stored data. The feature is one list of popup entries in `lua/plugins/ui.lua`.

## Popup entry

| Field | Meaning |
|-------|---------|
| Key | The key sequence, such as `]q` |
| Modes | normal, visual (`x`), operator-pending (`o`) |
| Label | Text in the popup |
| Hidden | The entry is not shown |
| Only if mapped | The entry is shown only when the mapping exists in the current file (`real`) |

Rules:

- An entry is either hidden or has a label.
- A label starts with a word and isn't a command name or mapping code (FR-003).

## Hidden entries

| Key | Modes |
|-----|-------|
| `](` `]{` `]<` `[<` | normal |
| `zd` `zD` `zE` | normal |
| `zf` | normal, visual |

## Labels in every file

| Next | Previous | Label after "Next" / "Previous" | Modes |
|------|----------|---------------------------------|-------|
| `]a` | `[a` | file in the argument list | normal |
| `]b` | `[b` | buffer | normal |
| `]l` | `[l` | location list item | normal |
| `]q` | `[q` | quickfix item | normal |
| `]t` | `[t` | matching tag | normal |
| `]<C-l>` | `[<C-l>` | file in the location list | normal |
| `]<C-q>` | `[<C-q>` | file in the quickfix list | normal |
| `]<C-t>` | `[<C-t>` | matching tag in the preview window | normal |
| `]%` | `[%` | unmatched group | visual, operator-pending |
| `])` | | unmatched ) | normal |
| | `[(` | unmatched ( | normal |
| `]}` | | unmatched }, in SQL files: CREATE statement | normal |
| | `[{` | unmatched {, in SQL files: CREATE statement | normal |

| Last | First | Label after "Last" / "First" | Modes |
|------|-------|------------------------------|-------|
| `]A` | `[A` | file in the argument list | normal |
| `]B` | `[B` | buffer | normal |
| `]L` | `[L` | location list item | normal |
| `]Q` | `[Q` | quickfix item | normal |
| `]T` | `[T` | matching tag | normal |

## Labels only where the mapping exists

| Next | Previous | Label after "Next" / "Previous" | Modes |
|------|----------|---------------------------------|-------|
| `]]` | `[[` | section or function, in SQL files: BEGIN | normal, visual, operator-pending |
| `][` | `[]` | end of section or function, in SQL files: END | normal, visual, operator-pending |
| `]"` | `["` | comment | normal, visual, operator-pending |
| `]m` | `[m` | method start | visual, operator-pending |
| `]M` | `[M` | method end | visual, operator-pending |
| `]}` | `[{` | CREATE statement | visual, operator-pending |

Entries not listed here already have a good label and stay as they are, such as `]c`, `]d`, `]w`, `]s` and normal-mode `]m`.
