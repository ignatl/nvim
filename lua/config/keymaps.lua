vim.keymap.set("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlighting" })

vim.keymap.set("n", "x", '"_x', { desc = "Delete character without copying" })
vim.keymap.set({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without copying" })
vim.keymap.set({ "n", "x" }, "<leader>p", '"0p', { desc = "Paste last yanked text" })

vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Go to window below" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Go to window above" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- The "o" flag in formatoptions continues comments: drop it for this one key, then restore it
local function open_line(key)
    return function()
        local saved = vim.bo.formatoptions
        vim.bo.formatoptions = saved:gsub("o", "")
        return key .. "<Cmd>setlocal formatoptions=" .. saved .. "<CR>"
    end
end
vim.keymap.set("n", "<leader>o", open_line("o"), { expr = true, desc = "Open line below without comment" })
vim.keymap.set("n", "<leader>O", open_line("O"), { expr = true, desc = "Open line above without comment" })

vim.keymap.set("n", "<leader>bh", function()
    local closed = 0
    for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        -- :bdelete without ! refuses buffers with unsaved changes and running terminals
        if #buf.windows == 0 and pcall(vim.cmd.bdelete, buf.bufnr) then
            closed = closed + 1
        end
    end
    vim.notify("Closed buffers: " .. closed)
end, { desc = "Close hidden buffers" })

vim.keymap.set({ "n", "x" }, "<leader>yf", function()
    require("utils").agent.copy_path()
end, { desc = "Copy path from the project root" })
vim.keymap.set({ "n", "x" }, "<leader>yp", function()
    require("utils").agent.copy_path({ absolute = true })
end, { desc = "Copy absolute path" })
vim.keymap.set("x", "<leader>yc", function()
    require("utils").agent.copy_code()
end, { desc = "Copy code block" })
vim.keymap.set("n", "<leader>yd", function()
    require("utils").agent.copy_diagnostics()
end, { desc = "Copy problems on the line" })

vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })
