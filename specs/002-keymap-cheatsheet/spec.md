# Feature Specification: Keymap Cheatsheet

**Feature Branch**: none, specified on `master`

**Created**: 2026-12-26

**Status**: Draft

**Input**: User description: "create an html cheatsheet on all the nvim keymaps"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Look up a key (Priority: P1)

I know what I want to do in Neovim but forgot the key. I open the cheatsheet in a browser, go to the
group for that task and read the key.

**Why this priority**: This is the purpose of the page.

**Independent Test**: Open the page, pick any action from the settings spec and find its key.

**Acceptance Scenarios**:

1. **Given** the page is open, **When** I look in the git group for "Stage or unstage hunk", **Then** I see `<leader>gh` and the modes it works in.
2. **Given** the page is open, **When** I use the browser's text search for "definition", **Then** it finds the `gd` row.
3. **Given** the computer is offline, **When** I open the page, **Then** it looks the same as online.

---

### User Story 2 - See keys that work only in one place (Priority: P2)

I am in the file explorer, the diff view or the completion menu and want to know which keys work there.

**Why this priority**: The keymap picker (`<leader>fk`) and the key hints don't list all of these keys in one place.

**Independent Test**: Compare the page's file explorer, diff view and completion groups with the settings spec.

**Acceptance Scenarios**:

1. **Given** the page is open, **When** I look at the diff view group, **Then** I see its own keys, such as `<leader>gu` and `]f`, separate from the general git keys.
2. **Given** the page is open, **When** I look at the completion group, **Then** I see what `Tab`, `<C-n>`, `<C-p>` and `<C-e>` do.

### Edge Cases

- The same key does different things in different places (`<leader>gh` in a file and in the diff view): each meaning has its own row in its own group.
- The same key has different actions by mode (`<leader>gr` on a hunk and on selected lines): the page shows both, each with its mode.
- Key names contain angle brackets (`<C-h>`, `<Esc>`): they are shown literally.
- `<leader>` is meaningless without its value: the page states that it is Space.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The cheatsheet MUST be a single HTML page that opens in a browser from disk, without a server or a network connection.
- **FR-002**: The page MUST list every keymap this config defines, including the keys it sets inside a plugin's own UI.
- **FR-003**: The page MUST list the built-in and plugin default keys that `specs/001-nvim-settings/spec.md` names as part of the setup, such as `K`, `grn` and `]b`.
- **FR-004**: Each row MUST show the key, the mode or modes it works in, and what it does.
- **FR-005**: Rows MUST be grouped by task, and keys that work only inside one plugin's UI MUST be in a group named after that UI.
- **FR-006**: The page MUST NOT list a key that the config turns off or that does nothing in this setup.
- **FR-007**: The page MUST state which key is the leader.
- **FR-008**: All text on the page MUST be in English and readable by the browser's text search.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of the keymaps defined in the config are on the page.
- **SC-002**: 100% of the keys named in the settings spec that work in this setup are on the page.
- **SC-003**: No row has a key, mode or action that differs from how Neovim behaves.
- **SC-004**: The key for a known action can be found in under 10 seconds.

## Assumptions

- "All keymaps" means the keys covered by FR-002 and FR-003. Neovim's other built-in keys (`w`, `dd`, `ciw`) are out of scope.
- The page is for one reader, the owner of this config, on a desktop browser.
- The page describes the config as it is when the page is made. Automatic updates are out of scope; a later keymap change needs a page update.
- The page is stored in this repo. The plan decides the exact path and whether the page is written by hand or generated.
- The browser's text search is enough, so the page has no search box of its own.
- Opening the page from inside Neovim is out of scope.
- This feature changes no keymaps or other editor behavior.
