local M = {}

-- Nested list: the nearest folder with any of these wins
local ROOT_MARKERS = { { ".git", "pyproject.toml", "package.json", "Makefile" } }
local MAX_PATH = 50

local function escape(text)
    return (text:gsub("%%", "%%%%"))
end

--- Project root folder of the current buffer, nil outside a project
function M.project_root()
    return vim.fs.root(0, ROOT_MARKERS)
end

--- Project root name, empty when the root is the current directory
function M.root()
    local root = vim.bo.buftype == "" and M.project_root()
    if not root or root == vim.fn.getcwd() then
        return ""
    end
    return escape(vim.fs.basename(root))
end

--- File path relative to the project root, long ones cut to first/…/parent/name
function M.path()
    local name = vim.api.nvim_buf_get_name(0)
    if name == "" then
        return "[No Name]"
    end
    if vim.bo.buftype ~= "" then
        return escape(vim.fs.basename(name))
    end
    local root = M.project_root()
    local path = root and vim.fs.relpath(root, name) or vim.fn.fnamemodify(name, ":~")
    local parts = vim.split(path, "/")
    if vim.fn.strchars(path) > MAX_PATH and #parts > 3 then
        path = table.concat({ parts[1], "…", parts[#parts - 1], parts[#parts] }, "/")
    end
    return escape(path)
end

--- Register being recorded into, since cmdheight 0 hides the built-in message
function M.recording()
    local register = vim.fn.reg_recording()
    return register ~= "" and "recording @" .. register or ""
end

return M
