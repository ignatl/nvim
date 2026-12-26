# Feature Specification: Fix Key Hints

**Feature Branch**: none, specified on `master`

**Created**: 2026-12-26

**Status**: Draft

**Input**: User description: "Help window for "]" seems like doesn't work. I believe there are many other help windows which don't work as well." (with a copy of the `]` popup, 26 entries)

## Observed Behavior

Checked on 2026-12-26 with this config, in a Markdown file with one git change. Each key was pressed
twice: after waiting for the popup, and quickly without it.

- The popup passes keys on correctly. All 26 `]` keys and 15 sequences from other popups (`[`, `g`, `z`, `<C-w>`,
  `<leader>`, `gr`, `'`, visual and operator-pending mode) gave the same result both ways.
- 3 `]` entries never do anything: `](`, `]{` and `]<`. `[<` has the same problem. The working keys `])` and `]}` are
  not listed.
- 12 `]` entries only showed an error, because there was nothing to go to: `a`, `A`, `l`, `L`, `<C-l>`, `q`, `Q`,
  `<C-q>`, `t`, `T`, `<C-t>` (no other file, location list, error list or tag), and `s` (spell checking is off).
- 11 of those entries, plus `b` and `B`, are labeled with a bare command name, such as `clast` or `lnfile`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Every listed key is real (Priority: P1)

I press `]`, wait for the popup and pick a key from it. The key does what its label says.

**Why this priority**: A popup that lists keys that do nothing can't be trusted, and this is the reported problem.

**Independent Test**: Go through the entries of a popup in a file where each has something to act on, and press each one.

**Acceptance Scenarios**:

1. **Given** the cursor is inside `( )`, **When** I press `]` and wait, **Then** the popup lists `)` and doesn't list `(`, and pressing `)` moves to the closing bracket.
2. **Given** the cursor is inside `{ }`, **When** I press `]` and wait, **Then** the popup lists `}` and doesn't list `{`, and pressing `}` moves to the closing brace.
3. **Given** any file, **When** I open the `]` or `[` popup, **Then** `<` is not listed.

---

### User Story 2 - Labels say what the key does (Priority: P2)

I read the popup and understand each entry without knowing Vim command names.

**Why this priority**: The keys work without it, but a label like `lnfile` doesn't help me choose.

**Independent Test**: Open the `]` and `[` popups and read the labels.

**Acceptance Scenarios**:

1. **Given** the `]` popup is open, **When** I read the entry for `b`, **Then** it says that it goes to the next buffer.
2. **Given** the `]` popup is open, **When** I read all entries, **Then** none is only a command name.

---

### User Story 3 - Keys with nothing to act on (Priority: P3)

I press a real key from the popup, but there is nothing for it to go to, for example `]q` with an empty error list.

**Why this priority**: The key is correct, but the result looks like a broken popup. A clear label explains the message.

**Independent Test**: Start Neovim with one file and no error list, then open the `]` popup and press `q`.

**Acceptance Scenarios**:

1. **Given** the error list is empty, **When** I open the `]` popup, **Then** `q` is listed with a label that names the list it moves through.
2. **Given** the error list is empty, **When** I press `q` in the `]` popup, **Then** Neovim shows "E42: No Errors" and the cursor doesn't move.

### Edge Cases

- A key exists only in some file types, such as `]]` in Markdown: it is listed only where it exists.
- A key is pressed quickly, before the popup opens: it does the same as when pressed from the popup.
- A key is real but its target is missing in this file, such as `])` outside brackets: it stays listed, and the cursor doesn't move.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: A popup MUST NOT list a key that does nothing in every file and situation.
- **FR-002**: The `]` popup MUST list `])` and `]}`, with labels that say where they go.
- **FR-003**: Every entry in the `]` and `[` popups MUST have a label that describes the action in words.
- **FR-004**: FR-001 MUST be checked for every popup: `]`, `[`, `g`, `gr`, `z`, `<C-w>`, `<leader>` and its groups, marks, registers, and the visual and operator-pending popups.
- **FR-005**: For a key that is real but has nothing to act on at the moment, the popup MUST keep listing it. Pressing it still shows Neovim's own message, such as "E42: No Errors".
- **FR-006**: What the keys themselves do MUST NOT change.
- **FR-007**: Section 3.3 of `specs/001-nvim-settings/spec.md` MUST describe the new behavior and have "Try it" steps for it.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 0 entries across all popups in FR-004 are keys that never do anything.
- **SC-002**: 0 entries in the `]` and `[` popups are labeled with only a command name.
- **SC-003**: 100% of the keys in the `]` and `[` popups give the same result pressed from the popup and pressed quickly.

## Assumptions

- Entries are not hidden or shown depending on the situation (decided 2026-12-27).
- "Doesn't work" means that pressing a listed key has no visible effect or shows an error. The popup itself opens and passes keys on.
- The popups outside `]` and `[` were only sampled, so the full list of wrong entries there is unknown until FR-004 is done.
- Rewriting labels is limited to `]` and `[`, where the command names were seen.
- The existing popup plugin stays. No new plugin is needed.
- The keymap picker (`<leader>fk`) and the cheatsheet from `specs/002-keymap-cheatsheet` are out of scope.
