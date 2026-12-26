--- Whether ruff has its own config in a parent folder. A pyproject.toml counts only with a [tool.ruff] table
local function ruff_configured(buf)
    return vim.fs.root(buf, function(name, dir)
        if name == "ruff.toml" or name == ".ruff.toml" then
            return true
        end
        if name ~= "pyproject.toml" then
            return false
        end
        for line in io.lines(vim.fs.joinpath(dir, name)) do
            if line:find("^%s*%[tool%.ruff[%.%]]") then
                return true
            end
        end
        return false
    end) ~= nil
end

require("conform").setup({
    formatters_by_ft = {
        python = { "ruff_format", lsp_format = "never" },
        lua = { "stylua" },
        sh = { "shfmt" },
        bash = { "shfmt" },
    },
    default_format_opts = { lsp_format = "fallback" },
    -- Saving a file type without a formatter is normal, not worth a message
    notify_no_formatters = false,
    format_on_save = function(buf)
        -- Set by :ToggleFormatter
        if vim.b[buf].format_on_save_off then
            return
        end
        -- Only on save: <leader>cf formats Python without a ruff config too
        if vim.bo[buf].filetype == "python" and not ruff_configured(buf) then
            return
        end
        return { timeout_ms = 1000 }
    end,
    formatters = {
        ruff_format = {
            -- A selection that ends on an empty line gets end column -1, which ruff rejects
            range_args = function(self, ctx)
                ctx.range["end"][2] = math.max(ctx.range["end"][2], 0)
                return require("conform.formatters.ruff_format").range_args(self, ctx)
            end,
        },
        stylua = {
            -- 4 spaces when the project has no config, stylua's default is tabs
            prepend_args = function(_, ctx)
                if vim.fs.root(ctx.dirname, { ".stylua.toml", "stylua.toml", ".editorconfig" }) then
                    return {}
                end
                return { "--indent-type", "Spaces", "--indent-width", "4" }
            end,
        },
    },
})
