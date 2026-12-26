# Tasks: Keymap Cheatsheet

**Input**: Design documents from `specs/002-keymap-cheatsheet/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

**Tests**: The spec asks for no test suite. `check.lua` already exists and is run as part of the tasks.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to

No task is marked [P]: all page content goes into one file.

## Phase 1: Setup

- [X] T001 Create `docs/keymaps.html` with the page title, a line saying that `<leader>` is Space, and inline CSS as decided in the "Appearance" section of research.md. No scripts, external files or URLs.

---

## Phase 2: Foundational

None. T001 is all that both stories need.

---

## Phase 3: User Story 1 - Look up a key (Priority: P1) 🎯 MVP

**Goal**: Every keymap from the two keymap files and every built-in key named in spec 001 is on the page, grouped by task.

**Independent Test**: `check.lua` reports 0 missing rows, and a browser search for `definition` finds the `gd` row.

- [X] T002 [US1] In `docs/keymaps.html`, add the groups Editing, Windows and buffers, Find, Code, Git, Copy for agent and Terminal with a row for every `keymap.set` call in `lua/config/keymaps.lua` and `lua/plugins/keymaps.lua`. Follow data-model.md for `Group.Title`, `Group.Note`, `Group.Rows`, `Keymap row.Key`, `Keymap row.Modes` and `Keymap row.Action`, and its one-line row format. Give the Code group a note that `gd` and `gD` use the language server only where one supports them.
- [X] T003 [US1] In `docs/keymaps.html`, add the keys from the "Built-in keys" table in research.md: `u` to Editing, `]b` and `[b` to Windows and buffers, the fold keys and `Enter` for the pager to a new group Folds and messages, the rest to Code. Follow data-model.md for `Keymap row.Key` and `Keymap row.Modes`.
- [X] T004 [US1] Run `nvim -l specs/002-keymap-cheatsheet/check.lua` and fix `docs/keymaps.html` until it reports `missing 0`.

**Checkpoint**: The page is usable for all keys that work in a normal file.

---

## Phase 4: User Story 2 - See keys that work only in one place (Priority: P2)

**Goal**: Keys that work only in one plugin's UI are in a group named after that UI.

**Independent Test**: Compare the five groups with their tables in research.md. `<leader>gh` is in both Git and Diff view, with different actions.

- [X] T005 [US2] In `docs/keymaps.html`, add the groups Completion menu, Pairs, File explorer, Diff view and Lazygit from the matching tables in research.md, placed in the group order from data-model.md. Follow data-model.md for `Group.Title`, `Keymap row.Key` and `Keymap row.Modes`. In Pairs, keys that share an action share one row, with a `<kbd>` for each key. Leave out the keys marked "Left out".
- [X] T006 [US2] Open Neovim and press the keys from T005 in the completion menu, file explorer, diff view and lazygit. Use a throwaway git repo in the scratchpad, because some of these keys stage, discard or delete. If a key behaves differently from research.md, correct both `specs/002-keymap-cheatsheet/research.md` and `docs/keymaps.html`.

**Checkpoint**: The page covers everything in FR-002 and FR-003.

---

## Phase 5: Polish & Cross-Cutting Concerns

- [X] T007 Run every step of `specs/002-keymap-cheatsheet/quickstart.md` on `docs/keymaps.html`, in light and dark mode, and fix what fails.

---

## Dependencies & Execution Order

- T001 comes first.
- US1: T002, then T003, then T004.
- US2: T005, then T006. It needs only T001, not US1, but edits the same file, so run it after US1.
- T007 comes last.
- If `specs/003-fix-key-hints` adds or changes a `keymap.set` call, run T004 again after it.

### Parallel Opportunities

None in the page itself. T006 can be split by plugin UI, since each is checked separately.

## Implementation Strategy

1. T001 to T004 give a usable page (MVP).
2. T005 and T006 add the plugin UIs.
3. T007 checks the whole page.

## Phase 6: Convergence

- [X] T008 CRITICAL: Record in the Constitution Check of `specs/002-keymap-cheatsheet/plan.md` that `stylua --check .` fails on 7 config files that failed before this feature, that this feature leaves them alone because reformatting them is unrelated to the page, and that only `check.lua` is held to the check. Correct the "no exceptions needed" line per Constitution: Development Workflow and Governance (contradicts)
- [X] T009 Document `.githooks/pre-commit`, requested on 2026-12-27: add it to the source tree in `specs/002-keymap-cheatsheet/plan.md`, correct the "only file this feature adds outside specs/" comment, and add the `git config core.hooksPath .githooks` step and a check of the hook to `specs/002-keymap-cheatsheet/quickstart.md` per plan: Structure Decision (unrequested)
