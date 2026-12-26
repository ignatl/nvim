return {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            workspace = {
                checkThirdParty = false,
                library = {
                    vim.env.VIMRUNTIME,
                    -- They define the globals Snacks and MiniIcons
                    vim.api.nvim_get_runtime_file("lua/snacks", false)[1],
                    vim.fs.dirname(vim.api.nvim_get_runtime_file("lua/mini/icons.lua", false)[1]),
                },
            },
        },
    },
}
