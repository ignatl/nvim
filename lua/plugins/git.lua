require("gitsigns").setup({
    -- So new files can be staged with <leader>gs too
    attach_to_untracked = true,
})

require("codediff").setup({
    diff = { compact = true, compact_context_lines = 8 },
    explorer = {
        view_mode = "tree",
        width = 50,
        auto_open_on_cursor = true,
        line_stats = { enabled = true, count_untracked = true },
    },
    keymaps = {
        view = {
            stage_hunk = "<leader>gh",
            unstage_hunk = "<leader>gu",
            discard_hunk = "<leader>gr",
            -- The defaults <leader>b and <leader>e clash with my keys
            toggle_explorer = "<leader>ge",
            focus_explorer = false,
        },
    },
})
