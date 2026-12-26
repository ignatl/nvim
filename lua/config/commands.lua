vim.api.nvim_create_user_command("ToggleFormatter", function()
    vim.b.format_on_save_off = not vim.b.format_on_save_off
    vim.notify("Format on save " .. (vim.b.format_on_save_off and "off" or "on") .. " for this buffer")
end, { desc = "Turn format on save off or on for the current buffer" })
