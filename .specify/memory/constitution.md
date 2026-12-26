# Neovim Config Constitution

## Core Principles

### I. Spec First

- `specs/001-nvim-settings/spec.md` is the source of truth for how this config behaves.
- A change in behavior MUST update the spec in the same commit, including the "Try it" steps
  of the section it touches.

### II. Built-in Before Plugin

- A feature MUST use the first option that covers it: a Neovim built-in, an installed plugin,
  a small helper in `lua/utils/`, a new plugin.
- A new plugin MUST have its reason written in the spec.

### III. Fixed Layout

- Plain Neovim settings go in `lua/config/`.
- Plugin setup goes in `lua/plugins/<group>.lua`.
- Language server settings go in `after/lsp/<name>.lua`.
- Shared helpers go in `lua/utils/`.
- All plugins MUST be installed by the single `vim.pack.add` call in `lua/plugins/init.lua`.

### IV. Keymaps in Two Files

- Keymaps that use a plugin MUST be in `lua/plugins/keymaps.lua`, all others in
  `lua/config/keymaps.lua`.
- Only keys local to a plugin's own UI (for example oil, codediff, blink.cmp) stay in its
  `setup()` call.
- Every keymap MUST have a `desc`, and every new prefix MUST have a which-key group.

Rationale: `<leader>fk` and the which-key popup show only what is described.

### V. Built-in Keys Stay

- Built-in normal-mode keys MUST NOT be overridden unless the spec lists the override.

### VI. No Silent Data Loss

- Buffers with unsaved changes MUST NOT be closed or overwritten without asking.
- Files deleted in the explorer MUST go to the Trash.
- Reloading a file changed on disk MUST be undoable with `u`.

Rationale: an agent edits the same files from another terminal pane.

### VII. Respect the Project's Style

- Python MUST be formatted on save only when the project configures ruff.
- Saving MUST NOT sort or remove imports.

Rationale: otherwise one save rewrites a whole file in someone else's style.

## Tooling and Performance Constraints

- Tools that Mason installs through npm MUST NOT be added, so that Node.js is not needed.
- Mason tools MUST be installed when missing and MUST NOT be updated automatically.
- Work done at startup or while typing MUST NOT block the editor. Tool and parser installs run
  in the background.
- Format on save MUST have a timeout.

## Development Workflow

- Comments MUST explain why, where the code can't show it.
- A workaround MUST have a comment in the form `shortcut: <limit>, <when to remove>`.
- A change is done only when all of these hold:
    - `nvim --headless +qa` prints no errors.
    - `stylua --check .` passes.
    - The "Try it" steps of the changed spec section work.

## Governance

- This constitution takes precedence over the spec, plans and tasks. A conflict is fixed in the
  lower document or by amending this one.
- An amendment is an edit to this file that updates the version and the amendment date.
- Versions follow semantic versioning:
    - MAJOR: a principle is removed or redefined incompatibly.
    - MINOR: a principle or section is added or materially expanded.
    - PATCH: wording is clarified without changing the meaning.
- Every plan and every review of a change MUST check it against these principles. An exception
  MUST be written down with its reason in the plan or the spec.

**Version**: 1.0.1 | **Ratified**: 2026-12-26 | **Last Amended**: 2026-12-26
