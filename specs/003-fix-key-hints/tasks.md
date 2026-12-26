# Tasks: Fix Key Hints

**Input**: Design documents from `specs/003-fix-key-hints/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

**Tests**: plan.md asks for one test script, `tests/key_hints.lua`. Each story adds its check first and sees it fail.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to

## Phase 1: Setup

None. which-key is installed and `tests/` exists.

---

## Phase 2: Foundational

**Purpose**: The frame of the test script, used by US1 and US2.

- [X] T001 Create `tests/key_hints.lua`. Wait until which-key has loaded (see the note under "Test" in research.md). For each file type of the parsers in section 4.1 of `specs/001-nvim-settings/spec.md`, plus `text`, open an empty buffer, set the file type and collect which-key's entries for normal, visual (`x`) and operator-pending (`o`) mode. Print each problem with its file type, mode and key. Exit with code 0 when there are none and a non-zero code otherwise, also when the script itself fails or finds no entries.

**Checkpoint**: `nvim --headless -i NONE +'luafile tests/key_hints.lua'` exits with code 0, because it checks nothing yet.

---

## Phase 3: User Story 1 - Every listed key is real (Priority: P1) 🎯 MVP

**Goal**: The popups don't list keys that never work, and `])` and `]}` are listed.

**Independent Test**: The test script passes with the checks from T002. In a file with `f(a, b)`, the `]` popup lists `)` and pressing it goes to the closing bracket.

- [X] T002 [US1] In `tests/key_hints.lua`, add two checks: no entry from the "Hidden entries" table in data-model.md is listed in its modes, and `])` and `]}` are listed in normal mode. Run the script and confirm that it reports all 8 hidden keys and both missing keys.
- [X] T003 [US1] In the which-key `spec` table in `lua/plugins/ui.lua`, hide the keys from the "Hidden entries" table, following data-model.md for `Popup entry.Hidden` and `Popup entry.Modes`. Add `])`, `[(`, `]}` and `[{` with their normal-mode labels, following data-model.md for `Popup entry.Label`. `]}` and `[{` need a function as label, because SQL files use them differently (see "How to hide and relabel" in research.md). Add a one-line comment on why the fold keys are hidden. Run the test script until it passes.

**Checkpoint**: The reported problem is fixed.

---

## Phase 4: User Story 2 - Labels say what the key does (Priority: P2)

**Goal**: Every `]` and `[` entry has a label in words.

**Independent Test**: The test script passes with the check from T004. The `]` popup shows "Next buffer" for `b`.

- [X] T004 [US2] In `tests/key_hints.lua`, add a check that every entry under `]` and `[` in all three modes follows the label rule in data-model.md for `Popup entry.Label`. Also check that `]]` is not listed in normal mode for `text`, which has no such mapping. Run the script and confirm that it reports command names such as `:cnext` and mapping code in Python, SQL and Vim files.
- [X] T005 [US2] In the which-key `spec` table in `lua/plugins/ui.lua`, add the remaining labels from the tables "Labels in every file" and "Labels only where the mapping exists" in data-model.md. Follow data-model.md for `Popup entry.Label`, `Popup entry.Modes` and `Popup entry.Only if mapped`. Don't change any keymap. Run the test script until it passes.

**Checkpoint**: Both popups can be read without knowing Vim command names.

---

## Phase 5: User Story 3 - Keys with nothing to act on (Priority: P3)

**Goal**: Real keys stay listed when they have no target, and Neovim's own message explains why nothing happened.

**Independent Test**: With an empty quickfix list, the `]` popup lists `q` as "Next quickfix item". Pressing it shows "E42: No Errors".

- [X] T006 [US3] Confirm that nothing in `lua/plugins/ui.lua` hides a key depending on the situation (FR-005). Then run step 4 of `specs/003-fix-key-hints/quickstart.md` in a real terminal session. No code is expected: the label comes from T005.

**Checkpoint**: All three stories work.

---

## Phase 6: Polish & Cross-Cutting Concerns

- [X] T007 [P] Update section 3.3 of `specs/001-nvim-settings/spec.md`: keys that never work in this config are hidden, `]` and `[` entries have labels in words, and keys with nothing to act on stay listed. Add "Try it" steps for each (FR-007).
- [X] T008 Run every step of `specs/003-fix-key-hints/quickstart.md`, including `nvim --headless +qa`. For step 9, compare `:checkhealth which-key` with its output on the last commit. Press all listed `]` and `[` keys once from the popup and once quickly, and confirm the same result (SC-003). Use a throwaway file, because some keys edit text.
- [X] T009 Run Mason's `stylua --check` on `tests/key_hints.lua` and `lua/plugins/ui.lua`. The test script must pass. In `ui.lua` only the differences that existed before this feature may remain (see the exception in plan.md).

---

## Dependencies & Execution Order

- T001 comes first.
- US1: T002, then T003.
- US2: T004, then T005. It needs only T001, but edits the same two files as US1, so run it after US1.
- US3: T006 needs T005.
- T008 and T009 come last. T007 must be in the same commit as `lua/plugins/ui.lua` (Constitution I).
- No task changes a `keymap.set` call, so the cheatsheet in `docs/keymaps.html` doesn't need an update.

### Parallel Opportunities

T007 edits a file that no other task touches, so it can run alongside any task after T001. The rest share `tests/key_hints.lua` and `lua/plugins/ui.lua`.

### Parallel Example: User Story 2

```text
Task: T005 labels in lua/plugins/ui.lua
Task: T007 section 3.3 in specs/001-nvim-settings/spec.md
```

US1 and US3 have no parallel tasks of their own.

## Implementation Strategy

1. T001 to T003 fix the reported problem (MVP).
2. T004 and T005 add the labels.
3. T006 confirms the behavior chosen in FR-005.
4. T007 to T009 update spec 001 and check the whole change.
