local M = {}

--- Open the current file as it was at the commit that last changed the current line, in a new tab
function M.open_line_commit()
    local file = vim.api.nvim_buf_get_name(0)
    local lnum = vim.api.nvim_win_get_cursor(0)[1]
    local eol = vim.bo.fileformat == "dos" and "\r\n" or "\n"
    -- Blame the buffer, not the file on disk: unsaved edits shift line numbers
    local blame = vim.system(
        { "git", "blame", "--porcelain", "-L", lnum .. "," .. lnum, "--contents", "-", "--", vim.fs.basename(file) },
        { cwd = vim.fs.dirname(file), stdin = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), eol) .. eol }
    ):wait()
    if blame.code ~= 0 then
        vim.notify(vim.trim(blame.stderr), vim.log.levels.ERROR)
        return
    end
    local sha, old_lnum = blame.stdout:match("^(%x+) (%d+)")
    if sha:match("^0+$") then
        vim.notify("This line isn't committed yet", vim.log.levels.WARN)
        return
    end
    -- The path at that commit, the file may have been renamed since
    local path = blame.stdout:match("\nfilename ([^\n]+)")
    require("gitsigns").show(
        sha .. ":" .. path,
        { open = "tabnew" },
        vim.schedule_wrap(function(err)
            if err then
                vim.notify(err, vim.log.levels.ERROR)
                return
            end
            vim.api.nvim_win_set_cursor(0, { tonumber(old_lnum), 0 })
        end)
    )
end

--- Diff of everything the current branch changed since it left the main branch, uncommitted changes included
function M.diff_branch()
    local cwd = vim.fs.root(0, ".git") or vim.fn.getcwd()
    -- origin/HEAD points at the remote's main branch, whatever its name
    for _, ref in ipairs({ "origin/HEAD", "origin/main", "origin/master", "main", "master" }) do
        if vim.system({ "git", "rev-parse", "--verify", "--quiet", ref }, { cwd = cwd }):wait().code == 0 then
            vim.cmd.CodeDiff(ref .. "...")
            return
        end
    end
    vim.notify("No main branch found", vim.log.levels.WARN)
end

--- Quit the focused lazygit float and open a file in the window it was opened from
--- Called by utils/lazygit_edit.lua
function M.edit_from_lazygit(path, line)
    local channel = vim.bo.channel
    vim.api.nvim_win_hide(0)
    vim.cmd.stopinsert()
    -- Unlike :edit, doesn't fail when the file is already open with unsaved changes
    local buf = vim.fn.bufadd(path)
    vim.bo[buf].buflisted = true
    vim.cmd.buffer(buf)
    if line then
        vim.api.nvim_win_set_cursor(0, { math.min(line, vim.api.nvim_buf_line_count(buf)), 0 })
    end
    vim.api.nvim_chan_send(channel, "q")
end

--- Build a link to the current line or the selected lines and pass it to `open`
--- It points to the last commit that changed the file
function M.link(open)
    local file = vim.api.nvim_buf_get_name(0)
    local dir = vim.fs.dirname(file)
    local commit = vim.system({ "git", "-C", dir, "log", "-n", "1", "--pretty=format:%H", "--", file }):wait().stdout
    if commit == "" then
        vim.notify("This file isn't committed, there is nothing to link to", vim.log.levels.WARN)
        return
    end
    if vim.system({ "git", "-C", dir, "branch", "-r", "--contains", commit }):wait().stdout == "" then
        vim.notify("The commit isn't pushed yet, the link won't open", vim.log.levels.WARN)
    end
    Snacks.gitbrowse({ what = "permalink", commit = commit, notify = false, open = open })
end

--- Copy a link to the current line or the selected lines
function M.copy_link()
    M.link(function(url)
        vim.fn.setreg("+", url)
        vim.notify("Copied " .. url)
    end)
end

return M
