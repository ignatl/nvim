# Implementation Plan: Fix Key Hints

**Branch**: `master` | **Date**: 2026-12-27 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/003-fix-key-hints/spec.md`

## Summary

Extend the `spec` table that `lua/plugins/ui.lua` already passes to which-key: hide the 8 keys that never
work, add `])` and `]}`, and give the `]` and `[` entries labels in words. No keymap changes. One test
script checks the popup entries for every file type in the config.

## Technical Context

**Language/Version**: Lua (LuaJIT), Neovim 0.13.0

**Primary Dependencies**: which-key.nvim 3.17.0, already installed

**Storage**: N/A

**Testing**: `tests/key_hints.lua`, run in headless Neovim with the real config, and the manual steps in quickstart.md

**Target Platform**: Neovim in a terminal on macOS

**Project Type**: Neovim config

**Performance Goals**: No visible delay when a popup opens

**Constraints**: What the keys do doesn't change (FR-006). Labels for file type keys show only where the key exists

**Scale/Scope**: 8 hidden keys and the labels listed in [data-model.md](data-model.md)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result |
|-----------|--------|
| I. Spec First | Pass. Section 3.3 of spec 001 and its "Try it" steps change in the same commit |
| II. Built-in Before Plugin | Pass. Uses options of an installed plugin |
| III. Fixed Layout | Pass. The entries go in `lua/plugins/ui.lua`, next to the existing groups. The constitution sets no place for tests, `tests/` already exists |
| IV. Keymaps in Two Files | Pass. The entries are popup labels and define no keymap |
| V. Built-in Keys Stay | Pass. Hidden keys keep their built-in behavior |
| VI. No Silent Data Loss | Pass. Not affected |
| VII. Respect the Project's Style | Pass. Not affected |

**After Phase 1**: same result, with one exception in the Development Workflow.

**Exception**: `stylua --check .` must pass before a change is done, but it already fails on files that
include `lua/plugins/ui.lua`. This feature doesn't reformat existing lines. The new lines and
`tests/key_hints.lua` must add no new differences.

## Project Structure

### Documentation (this feature)

```text
specs/003-fix-key-hints/
├── spec.md
├── plan.md
├── research.md
├── data-model.md        # Every hidden key and label
├── quickstart.md
├── checklists/requirements.md
└── tasks.md             # Created by /speckit-tasks
```

There is no `contracts/` folder: the feature has no interface for other programs.

### Source Code (repository root)

```text
lua/plugins/ui.lua                  # which-key setup: hidden keys and labels
tests/key_hints.lua                 # Checks the popup entries per file type
specs/001-nvim-settings/spec.md     # Section 3.3
```

**Structure Decision**: Everything stays in the existing which-key `setup()` call. A separate module isn't
needed for one table.
