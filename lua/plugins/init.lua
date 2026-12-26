-- Before vim.pack.add, to also catch the first install
vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("treesitter_update", {}),
    desc = "Update parsers to match the nvim-treesitter version",
    callback = function(ev)
        if ev.data.spec.name == "nvim-treesitter" and ev.data.kind ~= "delete" then
            -- Scheduled: on install the plugin isn't loaded yet
            vim.schedule(function()
                vim.cmd.TSUpdate()
            end)
        end
    end,
})

vim.pack.add({
    "https://github.com/craftzdog/solarized-osaka.nvim",
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/nvim-lualine/lualine.nvim",
    "https://github.com/b0o/incline.nvim",
    "https://github.com/rachartier/tiny-cmdline.nvim",
    "https://github.com/folke/snacks.nvim",
    "https://github.com/stevearc/oil.nvim",
    "https://github.com/folke/which-key.nvim",
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    "https://github.com/folke/todo-comments.nvim",
    "https://github.com/mason-org/mason.nvim",
    "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
    "https://github.com/neovim/nvim-lspconfig",
    -- Release tags have a prebuilt binary
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1") },
    "https://github.com/nvim-mini/mini.pairs",
    "https://github.com/stevearc/conform.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",
    "https://github.com/esmuellert/codediff.nvim",
})

require("plugins.ui")
require("plugins.snacks")
require("plugins.explorer")
require("plugins.syntax")
require("plugins.lsp")
require("plugins.completion")
require("plugins.editing")
require("plugins.formatting")
require("plugins.git")

-- Last, so all plugins are set up first
require("plugins.keymaps")
