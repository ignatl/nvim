-- Prints every keymap from the two keymap files that has no matching row on the page
-- Usage, from the repo root: nvim -l specs/002-keymap-cheatsheet/check.lua [page]
local function read(path)
    local file = assert(io.open(path))
    local text = file:read("*a")
    file:close()
    return text
end

local mode_names = { n = "normal", x = "visual", i = "insert", c = "command", t = "terminal" }
local escapes = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" }
local page = read(arg[1] or "docs/keymaps.html")
local checked, missing = 0, 0

for _, path in ipairs({ "lua/config/keymaps.lua", "lua/plugins/keymaps.lua" }) do
    for call in read(path):gmatch("keymap%.set(%b())") do
        local modes, key = call:match('^%((%b{}), "(.-)"')
        if not modes then
            modes, key = call:match('^%(("%a"), "(.-)"')
        end
        local desc = call:match('desc = "(.-)"')
        assert(modes and key and desc, "can't read keymap.set" .. call)

        local names = {}
        for mode in modes:gmatch("%a") do
            names[#names + 1] = assert(mode_names[mode], "unknown mode " .. mode)
        end
        local row = ("<tr><td><kbd>%s</kbd></td><td>%s</td><td>%s</td></tr>"):format(
            key:gsub("[&<>]", escapes),
            table.concat(names, ", "),
            (desc:gsub("[&<>]", escapes))
        )
        checked = checked + 1
        if not page:find(row, 1, true) then
            missing = missing + 1
            print("missing: " .. row)
        end
    end
end

print(("checked %d, missing %d"):format(checked, missing))
os.exit(missing == 0 and 0 or 1)
