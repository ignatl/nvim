local kind_icon = {
    text = function(ctx)
        return (MiniIcons.get("lsp", ctx.kind)) .. ctx.icon_gap
    end,
    highlight = function(ctx)
        return (select(2, MiniIcons.get("lsp", ctx.kind)))
    end,
}

-- Also gives every language server its completion capabilities, from its own plugin/ file
require("blink.cmp").setup({
    keymap = {
        preset = "none",
        ["<Tab>"] = { "snippet_forward", "accept", "fallback" },
        ["<C-n>"] = { "select_next", "show" },
        ["<C-p>"] = { "select_prev", "fallback_to_mappings" },
        ["<C-e>"] = { "hide", "fallback" },
    },
    completion = {
        -- Without auto_insert, moving through the menu leaves the text alone, so Enter never accepts
        list = { selection = { preselect = true, auto_insert = false } },
        accept = { auto_brackets = { enabled = true } },
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        ghost_text = { enabled = false },
        menu = { draw = { treesitter = { "lsp" }, components = { kind_icon = kind_icon } } },
    },
    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
            buffer = {
                opts = {
                    -- All open files, the default is only the visible ones
                    get_bufnrs = function()
                        return vim.tbl_filter(function(buf)
                            return vim.api.nvim_buf_is_loaded(buf)
                                and vim.bo[buf].buflisted
                                and vim.bo[buf].buftype == ""
                        end, vim.api.nvim_list_bufs())
                    end,
                },
            },
        },
    },
    cmdline = {
        keymap = {
            preset = "inherit",
            -- Nothing is preselected here, so Tab takes the first item
            ["<Tab>"] = { "select_and_accept", "show" },
        },
        completion = {
            list = { selection = { preselect = false, auto_insert = false } },
            menu = {
                auto_show = function()
                    return vim.fn.getcmdtype() == ":"
                end,
            },
            ghost_text = { enabled = false },
        },
    },
})
