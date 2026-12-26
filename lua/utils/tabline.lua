local M = {}

-- Slanted edges that widen towards the bottom
local LEFT, RIGHT = "\u{e0ba}", "\u{e0b8}"
local PADDING = "   "

-- The last active listed buffer: keeps the scroll position while a picker or oil has the focus
local anchor

--- File name of a buffer, empty when it has none
local function basename(buf)
    return vim.bo[buf].buftype ~= "terminal" and vim.fs.basename(vim.api.nvim_buf_get_name(buf)) or ""
end

local function label(buf, is_duplicate)
    if vim.bo[buf].buftype == "terminal" then
        return "[Terminal]"
    end
    local name = basename(buf)
    if name == "" then
        return "[No Name]"
    end
    local icon = require("mini.icons").get("file", name)
    if vim.fn.strchars(name) > 20 then
        name = vim.fn.strcharpart(name, 0, 17) .. "…"
    end
    if is_duplicate then
        name = vim.fs.basename(vim.fs.dirname(vim.api.nvim_buf_get_name(buf))) .. "/" .. name
    end
    return icon .. " " .. name
end

function M.render()
    local current = vim.api.nvim_get_current_buf()
    local bufs = vim.tbl_filter(function(buf)
        return vim.bo[buf].buflisted
    end, vim.api.nvim_list_bufs())

    local count = {}
    for _, buf in ipairs(bufs) do
        local name = basename(buf)
        count[name] = (count[name] or 0) + 1
    end

    if vim.bo[current].buflisted then
        anchor = current
    end
    local entries, active = {}, 1
    for i, buf in ipairs(bufs) do
        local bo = vim.bo[buf]
        local unsaved = bo.modified and bo.buftype == ""
        local text = PADDING .. (unsaved and "[+] " or "") .. label(buf, count[basename(buf)] > 1) .. PADDING
        local group = buf == current and "TabLineSel" or "TabLine"
        entries[i] = {
            width = vim.fn.strdisplaywidth(LEFT .. text .. RIGHT),
            text = ("%%#%sSep#%s%%#%s#%s%%#%sSep#%s"):format(
                group,
                LEFT,
                group,
                (text:gsub("%%", "%%%%")),
                group,
                RIGHT
            ),
        }
        if buf == anchor then
            active = i
        end
    end

    -- Drop entries from the left until the active one fits, then add as many as fit after it
    local first, width = 1, 0
    for i = 1, active do
        width = width + (entries[i] and entries[i].width or 0)
    end
    while first < active and width > vim.o.columns do
        width = width - entries[first].width
        first = first + 1
    end
    local out = {}
    for i = first, #entries do
        if i > active then
            width = width + entries[i].width
            if width > vim.o.columns then
                break
            end
        end
        out[#out + 1] = entries[i].text
    end
    return table.concat(out) .. "%#TabLineFill#"
end

return M
