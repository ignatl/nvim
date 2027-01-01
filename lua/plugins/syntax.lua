-- Runs in the background, does nothing for installed parsers
require("nvim-treesitter").install({
    "python",
    "sql",
    "lua",
    "bash",
    "json",
    "yaml",
    "toml",
    "csv",
    "dockerfile",
    "make",
    "markdown",
    "markdown_inline",
    "vim",
    "vimdoc",
    "query",
    "regex",
    "diff",
    "gitcommit",
    "git_rebase",
    "gitignore",
    "html",
    "css",
    "javascript",
    "typescript",
})

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("treesitter_start", {}),
    desc = "Treesitter highlighting and indentation",
    callback = function(ev)
        local parser = vim.treesitter.get_parser(ev.buf, nil, { error = false })
        if not parser then
            return
        end
        vim.treesitter.start(ev.buf)
        -- If an edit triggers the first fold computation, folds fail with "Index out of bounds"
        -- shortcut: works around a Neovim bug, remove when neovim/neovim#42305 is released
        vim.schedule(function()
            if vim.api.nvim_buf_is_loaded(ev.buf) then
                vim.api.nvim_buf_call(ev.buf, function()
                    vim.treesitter.foldexpr(1)
                end)
            end
        end)
        -- Languages without an indents query keep Neovim's built-in indentation
        if ev.match ~= "python" and vim.treesitter.query.get(parser:lang(), "indents") then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

-- Same bracket style as `ruff format`
vim.g.python_indent = { open_paren = "shiftwidth()", closed_paren_align_last_line = false }

require("todo-comments").setup()
