-- Unlike lazygit's own Neovim preset, opens files in the current window instead of a new tab
local lazygit_edit = 'nvim -l "' .. vim.fn.stdpath("config") .. '/lua/utils/lazygit_edit.lua" '

require("snacks").setup({
    notifier = { enabled = true },
    indent = { enabled = true },
    statuscolumn = { enabled = true },
    words = { enabled = true },
    scroll = { enabled = false },
    lazygit = {
        config = {
            os = {
                edit = lazygit_edit .. "{{filename}}",
                editAtLine = lazygit_edit .. "{{filename}} {{line}}",
                openDirInEditor = lazygit_edit .. "{{dir}}",
            },
        },
        win = {
            keys = {
                -- Replaces the double <Esc> of snacks, nowait skips the <Esc><Esc> mapping
                term_normal = { "<Esc>", "<Esc>", mode = "t", nowait = true, desc = "Send Esc to lazygit" },
            },
        },
    },
    -- Files and grep already skip .git/ and everything in .gitignore
    picker = {
        sources = {
            files = { hidden = true },
            grep = { hidden = true },
            todo_comments = { hidden = true },
            buffers = {
                jump = { reuse_win = true },
                -- Without this, jumping to a visible buffer moves its cursor to an older position
                transform = function(item)
                    local win = vim.fn.bufwinid(item.buf)
                    if win ~= -1 then
                        item.pos = vim.api.nvim_win_get_cursor(win)
                    end
                end,
            },
        },
    },
})

-- shortcut: the LSP picker for callers uses an undefined global `wrap`, remove once snacks.nvim fixes it
_G.wrap = _G.wrap or Snacks.util.lsp.wrap
