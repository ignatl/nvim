-- Copies context to paste into Claude Code
local M = {}

local function copy(text)
    vim.fn.setreg("+", text)
    vim.notify(text)
end

--- Path of the current file with the current line or the selected lines, nil with a warning if there is no file
local function location(absolute)
    local path = vim.api.nvim_buf_get_name(0)
    if path == "" or vim.bo.buftype ~= "" then
        vim.notify("This buffer has no file, nothing to copy", vim.log.levels.WARN)
        return
    end
    local root = not absolute and require("utils.statusline").project_root()
    path = root and vim.fs.relpath(root, path) or path

    local first, last = vim.fn.line("."), vim.fn.line(".")
    if vim.fn.mode():find("[vV\22]") then
        first, last = math.min(first, vim.fn.line("v")), math.max(first, vim.fn.line("v"))
        -- Leave visual mode, like the built-in y
        vim.cmd.normal({ "\27", bang = true })
    end
    return path .. "#L" .. first .. (last > first and "-L" .. last or ""), first, last
end

--- Copy the path with the current line or the selected lines
function M.copy_path(opts)
    local loc = location(opts and opts.absolute)
    if loc then
        copy(loc)
    end
end

--- Copy the selected lines as a Markdown code block under their path
function M.copy_code()
    local loc, first, last = location()
    if not loc then
        return
    end
    local code = table.concat(vim.api.nvim_buf_get_lines(0, first - 1, last, false), "\n")
    -- The fence has to be longer than any run of backticks in the code
    local fence = "```"
    while code:find(fence, 1, true) do
        fence = fence .. "`"
    end
    copy(loc .. "\n\n" .. fence .. vim.bo.filetype .. "\n" .. code .. "\n" .. fence)
end

--- Copy the problems on the current line, one per line
function M.copy_diagnostics()
    local loc, line = location()
    if not loc then
        return
    end
    local problems = vim.tbl_map(function(d)
        local origin = vim.trim((d.source or "") .. " " .. (d.code or ""))
        -- basedpyright indents the extra lines of a message with non-breaking spaces
        local message = d.message:gsub("\194\160", " "):gsub("%s*\n%s*", "; ")
        return loc .. ": " .. message .. (origin ~= "" and " (" .. origin .. ")" or "")
    end, vim.diagnostic.get(0, { lnum = line - 1 }))
    if #problems == 0 then
        vim.notify("No problems on this line, nothing to copy", vim.log.levels.WARN)
        return
    end
    copy(table.concat(problems, "\n"))
end

return M
