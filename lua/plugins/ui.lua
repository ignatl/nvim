require("solarized-osaka").setup({
    style = "vivid",
    transparent = true,
    -- Colors for utils/tabline.lua
    on_highlights = function(hl, c)
        hl.TabLineSel = { fg = c.base4, bg = c.yellow, bold = true }
        hl.TabLineSelSep = { fg = c.yellow }
        hl.TabLine = { fg = c.base0, bg = c.base02 }
        hl.TabLineSep = { fg = c.base02 }
        hl.TabLineFill = {}
    end,
})
vim.cmd.colorscheme("solarized-osaka")
vim.o.tabline = "%!v:lua.require'utils'.tabline.render()"
vim.o.showtabline = 2

require("mini.icons").setup()
-- Plugins that ask for nvim-web-devicons get mini.icons instead
MiniIcons.mock_nvim_web_devicons()

local lualine = require("lualine")
local statusline = require("utils").statusline
local icons = require("utils").icons
lualine.setup({
    options = {
        theme = "auto",
        globalstatus = true,
        refresh = {
            -- The defaults already include cursor moves
            events = vim.list_extend(
                lualine.get_config().options.refresh.events,
                { "RecordingEnter", "RecordingLeave" }
            ),
        },
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = {
            statusline.root,
            { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
            statusline.path,
        },
        lualine_x = { statusline.recording, { "diagnostics", symbols = icons.diagnostics }, "diff" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
    },
})

require("incline").setup({
    -- Only the focused window: other splits keep their tag wherever their cursor was left
    hide = { cursorline = "focused_win" },
    render = function(props)
        local name = vim.fs.basename(vim.api.nvim_buf_get_name(props.buf))
        local icon, icon_hl = MiniIcons.get("file", name)
        return {
            name ~= "" and { icon, " ", group = icon_hl } or "",
            name ~= "" and name or "[No Name]",
            vim.bo[props.buf].modified and " [+]" or "",
        }
    end,
})

require("tiny-cmdline").setup({
    position = { x = "50%", y = "20%" },
    -- Keeps the completion menu attached to the box
    on_reposition = require("tiny-cmdline").adapters.blink,
})

-- SQL files map ]}, [{, ]], [[, ][ and [] to something else
local function sql_label(sql, other)
    return function()
        return vim.bo.filetype == "sql" and sql or other
    end
end

require("which-key").setup({
    spec = {
        { "<leader>f", group = "find" },
        { "<leader>b", group = "buffers" },
        { "<leader>c", group = "code" },
        { "<leader>g", group = "git", mode = { "n", "x" } },
        { "<leader>y", group = "copy for agent", mode = { "n", "x" } },
        { "gr", group = "LSP" },

        -- which-key lists these, but Neovim has no such keys
        { hidden = true, { "](" }, { "]{" }, { "]<" }, { "[<" } },
        -- These fail with foldmethod "expr"
        { hidden = true, { "zf", mode = { "n", "x" } }, { "zd" }, { "zD" }, { "zE" } },

        { "])", desc = "Next unmatched )" },
        { "[(", desc = "Previous unmatched (" },
        { "]}", desc = sql_label("Next CREATE statement", "Next unmatched }") },
        { "[{", desc = sql_label("Previous CREATE statement", "Previous unmatched {") },

        -- Neovim describes these with command names, such as :cnext
        { "]a", desc = "Next file in the argument list" },
        { "[a", desc = "Previous file in the argument list" },
        { "]A", desc = "Last file in the argument list" },
        { "[A", desc = "First file in the argument list" },
        { "]b", desc = "Next buffer" },
        { "[b", desc = "Previous buffer" },
        { "]B", desc = "Last buffer" },
        { "[B", desc = "First buffer" },
        { "]l", desc = "Next location list item" },
        { "[l", desc = "Previous location list item" },
        { "]L", desc = "Last location list item" },
        { "[L", desc = "First location list item" },
        { "]q", desc = "Next quickfix item" },
        { "[q", desc = "Previous quickfix item" },
        { "]Q", desc = "Last quickfix item" },
        { "[Q", desc = "First quickfix item" },
        { "]t", desc = "Next matching tag" },
        { "[t", desc = "Previous matching tag" },
        { "]T", desc = "Last matching tag" },
        { "[T", desc = "First matching tag" },
        { "]<C-l>", desc = "Next file in the location list" },
        { "[<C-l>", desc = "Previous file in the location list" },
        { "]<C-q>", desc = "Next file in the quickfix list" },
        { "[<C-q>", desc = "Previous file in the quickfix list" },
        { "]<C-t>", desc = "Next matching tag in the preview window" },
        { "[<C-t>", desc = "Previous matching tag in the preview window" },

        {
            mode = { "x", "o" },
            { "]%", desc = "Next unmatched group" },
            { "[%", desc = "Previous unmatched group" },
        },

        -- Only some file types map these, real hides them in the others
        {
            real = true,
            mode = { "n", "x", "o" },
            { "]]", desc = sql_label("Next BEGIN", "Next section or function") },
            { "[[", desc = sql_label("Previous BEGIN", "Previous section or function") },
            { "][", desc = sql_label("Next END", "Next end of section or function") },
            { "[]", desc = sql_label("Previous END", "Previous end of section or function") },
            { ']"', desc = "Next comment" },
            { '["', desc = "Previous comment" },
        },
        {
            real = true,
            mode = { "x", "o" },
            { "]m", desc = "Next method start" },
            { "[m", desc = "Previous method start" },
            { "]M", desc = "Next method end" },
            { "[M", desc = "Previous method end" },
            { "]}", desc = "Next CREATE statement" },
            { "[{", desc = "Previous CREATE statement" },
        },
    },
})
