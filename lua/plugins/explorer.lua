require("oil").setup({
    columns = { "icon", "permissions", "size", "mtime" },
    delete_to_trash = true,
    lsp_file_methods = { autosave_changes = true },
    view_options = { show_hidden = true },
    -- The width covers the file list and the preview together
    float = { max_width = 200 },
    -- Keys inside oil buffers, on top of oil's defaults (Enter, -)
    keymaps = {
        q = { "actions.close", mode = "n" },
        -- Keep the window keys from config/keymaps.lua
        ["<C-h>"] = false,
        ["<C-l>"] = false,
    },
})

vim.api.nvim_create_autocmd("BufWinEnter", {
    group = vim.api.nvim_create_augroup("oil_unlisted", {}),
    pattern = "oil://*",
    desc = "Keep oil out of the tabline and ]b / [b: it lists a directory that is opened again with :e",
    callback = function(ev)
        vim.bo[ev.buf].buflisted = false
    end,
})
