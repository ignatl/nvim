# Implementation Plan: Keymap Cheatsheet

**Branch**: `master` | **Date**: 2026-12-26 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-keymap-cheatsheet/spec.md`

## Summary

Write one static page by hand, `docs/keymaps.html`: a table per task group with key, mode and action.
A Lua script, [check.lua](check.lua), compares the page with the two keymap files. Keys that
live elsewhere are listed in [research.md](research.md) and compared by eye.

## Technical Context

**Language/Version**: HTML and CSS, no JavaScript

**Primary Dependencies**: None

**Storage**: N/A

**Testing**: `check.lua`, run with `nvim -l`, and the manual checks in quickstart.md

**Target Platform**: Desktop browser, page opened from disk

**Project Type**: Single static page in a Neovim config repo

**Performance Goals**: None beyond SC-004 (a known action's key is found in under 10 seconds)

**Constraints**: One file, no external fonts, styles or scripts

**Scale/Scope**: 57 rows from the two keymap files, plus the keys listed in research.md

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result |
|-----------|--------|
| I. Spec First | Pass. Editor behavior doesn't change, so spec 001 needs no edit |
| II. Built-in Before Plugin | Pass. No plugin or helper is added |
| III. Fixed Layout | Pass. The config loads no new Lua file: `check.lua` stays in the spec folder. The constitution sets no place for docs |
| IV. Keymaps in Two Files | Pass. No keymap is added. The rule lets the check read only two files |
| V. Built-in Keys Stay | Pass. No keymap changes |
| VI. No Silent Data Loss | Pass. Nothing runs in the editor |
| VII. Respect the Project's Style | Pass. No Python and no format-on-save change |

**After Phase 1**: same result for the principles, with one exception in the Development Workflow.

**Exception**: `stylua --check .` must pass before a change is done, but it fails on 7 config files:
`keymaps.lua` in `lua/config/` and `lua/plugins/`, `syntax.lua`, `ui.lua` and `completion.lua` in
`lua/plugins/`, `tabline.lua` and `git.lua` in `lua/utils/`. They failed before this feature.
Reformatting them has nothing to do with the page, so this feature leaves them alone and holds only
`check.lua` to the check.

## Project Structure

### Documentation (this feature)

```text
specs/002-keymap-cheatsheet/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── check.lua            # Compares the page with the keymap files
├── checklists/requirements.md
└── tasks.md             # Created by /speckit-tasks
```

There is no `contracts/` folder: the page has no interface for other programs. The row format that the
check depends on is in data-model.md.

### Source Code (repository root)

```text
.githooks/
└── pre-commit           # Blocks a commit when the page doesn't match the keymap files, or tests/key_hints.lua or tests/folds.lua fails
docs/
└── keymaps.html         # The cheatsheet
```

**Structure Decision**: `docs/` keeps the page apart from the files Neovim loads. The hook was requested
on 2026-12-27, after the first version of this plan. It is in the repo so that it is versioned, and each
clone turns it on once (see quickstart.md). It checks the page and never edits it.
It also runs `tests/key_hints.lua` (see section 3.3 of `specs/001-nvim-settings/spec.md`).
