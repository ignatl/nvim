-- Checks that an edit right after the file type is set again doesn't break Treesitter folds
-- Run: nvim --headless -i NONE +'luafile tests/folds.lua'

local function settle()
    vim.wait(100, function()
        return false
    end)
end

local function run()
    -- Longer titles don't trigger the error
    local lines = {}
    for i = 1, 31 do
        vim.list_extend(lines, { "# T" .. i, "", "text" })
    end
    vim.bo.filetype = "markdown"
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    settle()
    assert(vim.fn.foldlevel(1) == 1, "no fold on the first line")
    -- Clears Neovim's fold state but not the folds
    vim.cmd("doautocmd FileType markdown")
    settle()
    vim.v.errmsg = ""
    vim.cmd("normal! ggJ")
    settle()
    assert(vim.v.errmsg == "", vim.v.errmsg)
end

local ok, err = xpcall(run, debug.traceback)
if not ok then
    io.stderr:write(err .. "\n")
end
vim.cmd(ok and "qall!" or "cquit 1")
