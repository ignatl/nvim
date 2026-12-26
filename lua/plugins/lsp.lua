-- Also puts the installed tools on Neovim's PATH, so it comes before vim.lsp.enable
require("mason").setup()
-- Installs what is missing on start, never updates
-- No tools that Mason installs through npm, so that Node.js isn't needed
require("mason-tool-installer").setup({
    ensure_installed = {
        -- Pinned: the version Mason asks for may not be on the configured PyPI index yet
        { "basedpyright", version = "1.40.2" },
        "ruff",
        "lua-language-server",
        "stylua",
        "shfmt",
    },
})

vim.lsp.config("*", {
    capabilities = {
        -- oil sends these when a file is renamed, but Neovim doesn't announce them by default
        workspace = { fileOperations = { willRename = true, didRename = true } },
        -- Neovim 0.13 announces this, but blink.cmp 1 doesn't support it, and items lose their documentation
        textDocument = { completion = { completionList = { applyKindSupport = false } } },
    },
})

-- Per-server settings are in after/lsp/
vim.lsp.enable({ "basedpyright", "ruff", "lua_ls" })
