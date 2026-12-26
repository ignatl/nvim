vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.o.mouse = ""
vim.o.clipboard = "unnamedplus"

vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.expandtab = true
vim.o.smartindent = true

vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.colorcolumn = "120"
vim.o.wrap = false
-- scrolloff depends on the window height, see config/autocmds.lua
vim.o.sidescrolloff = 8
vim.o.signcolumn = "yes"
vim.o.cmdheight = 0
vim.o.laststatus = 3
vim.o.winborder = "rounded"
vim.o.pumheight = 10
vim.o.pumblend = 10
vim.o.showmatch = true
vim.o.matchtime = 2
vim.o.title = true
vim.o.fillchars = "diff:╱"

vim.o.ignorecase = true
vim.o.smartcase = true
vim.opt.path:append("**")
vim.o.wildmode = "longest,list"
vim.o.wildignore = "*/.venv/*,*/__pycache__/*,*/node_modules/*,*.pyc,*.o"

vim.o.swapfile = false
vim.o.writebackup = false
vim.o.undofile = true
-- Reloading a changed file can be undone at any file size, the default stops at 10000 lines
vim.o.undoreload = -1
vim.o.undodir = vim.fn.stdpath("cache") .. "/undodir"

vim.o.updatetime = 300
vim.o.timeoutlen = 500
vim.o.ttimeoutlen = 0

vim.o.splitbelow = true
vim.o.splitright = true
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 99

local icons = require("utils").icons.diagnostics
vim.diagnostic.config({
    severity_sort = true,
    update_in_insert = false,
    underline = true,
    virtual_text = { prefix = "●", source = "if_many" },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = icons.error,
            [vim.diagnostic.severity.WARN] = icons.warn,
            [vim.diagnostic.severity.INFO] = icons.info,
            [vim.diagnostic.severity.HINT] = icons.hint,
        },
    },
    float = { source = true },
    jump = {
        on_jump = function(_, buf)
            vim.diagnostic.open_float({ bufnr = buf, scope = "cursor", focus = false })
        end,
    },
})

vim.opt.messagesopt:append({ timeout = "5000", pager = "<CR>" })
require("vim._core.ui2").enable({
    msg = {
        targets = {
            default = "msg",
            -- Any output of a command typed on the command line, whatever its kind
            typed_cmd = "cmd",

            search_cmd = "cmd",
            search_count = "cmd",
            completion = "cmd",
            wildlist = "cmd",
            confirm = "cmd",

            emsg = "pager",
            echoerr = "pager",
            lua_error = "pager",
            rpc_error = "pager",
            list_cmd = "pager",
            verbose = "pager",
            shell_cmd = "pager",
            shell_out = "pager",
            shell_err = "pager",
            shell_ret = "pager",
            progress = "pager",
        },
        msg = { height = 0.3 },
        pager = { height = 0.5 },
    },
})
