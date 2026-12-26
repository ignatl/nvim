vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "WinResized" }, {
    group = vim.api.nvim_create_augroup("scrolloff", {}),
    desc = "Keep scrolloff at 15% of the window height",
    callback = function()
        vim.o.scrolloff = math.floor(vim.api.nvim_win_get_height(0) * 0.15)
    end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("yank_flash", {}),
    desc = "Flash yanked text",
    callback = function()
        -- Neovim 0.12 only has on_yank, which 0.13 deprecates
        (vim.hl.hl_op or vim.hl.on_yank)()
    end,
})

local cursorline = vim.api.nvim_create_augroup("cursorline", {})
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
    group = cursorline,
    desc = "Show the cursorline in the active window",
    callback = function()
        vim.wo[0][0].cursorline = true
    end,
})
vim.api.nvim_create_autocmd("WinLeave", {
    group = cursorline,
    desc = "Hide the cursorline in inactive windows",
    callback = function()
        vim.wo[0][0].cursorline = false
    end,
})

vim.api.nvim_create_autocmd("BufAdd", {
    group = vim.api.nvim_create_augroup("tabline_redraw", {}),
    desc = "Show buffers added in the background in the tabline",
    callback = vim.schedule_wrap(function()
        vim.cmd.redrawtabline()
    end),
})
