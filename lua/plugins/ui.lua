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
            events = vim.list_extend(lualine.get_config().options.refresh.events, { "RecordingEnter", "RecordingLeave" }),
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

require("which-key").setup({
    spec = {
        { "<leader>f", group = "find" },
        { "<leader>b", group = "buffers" },
        { "<leader>c", group = "code" },
        { "<leader>g", group = "git", mode = { "n", "x" } },
        { "<leader>y", group = "copy for agent", mode = { "n", "x" } },
        { "gr", group = "LSP" },
    },
})
