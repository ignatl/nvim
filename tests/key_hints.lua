-- Checks the which-key popup entries in every file type this config has a parser for
-- Run: nvim --headless -i NONE +'luafile tests/key_hints.lua'

local filetypes = {
    "text",
    "python",
    "sql",
    "lua",
    "sh",
    "bash",
    "json",
    "yaml",
    "toml",
    "csv",
    "dockerfile",
    "make",
    "markdown",
    "vim",
    "help",
    "query",
    "regex",
    "diff",
    "gitcommit",
    "gitrebase",
    "gitignore",
    "html",
    "css",
    "javascript",
    "typescript",
}

-- Keys that never work in a normal file with this config
local dead = {
    n = { "](", "]{", "]<", "[<", "zf", "zd", "zD", "zE" },
    x = { "zf" },
    o = {},
}

-- These keys jump to something else in SQL files
local sql_labels = {
    ["]]"] = "Next BEGIN",
    ["[["] = "Previous BEGIN",
    ["]["] = "Next END",
    ["[]"] = "Previous END",
    ["]}"] = "Next CREATE statement",
    ["[{"] = "Previous CREATE statement",
}

local function entries(mode)
    local found = {}
    require("which-key.buf").get({ mode = mode, update = true }).tree:walk(function(node)
        found[node.keys] = node
    end)
    return found
end

local function run()
    assert(
        vim.wait(5000, function()
            return require("which-key.config").loaded
        end),
        "which-key didn't load"
    )

    local problems = {}
    local function check(ok, ...)
        if not ok then
            table.insert(problems, table.concat({ ... }, " "))
        end
    end
    for _, filetype in ipairs(filetypes) do
        vim.cmd.enew({ bang = true })
        vim.bo.filetype = filetype
        for _, mode in ipairs({ "n", "x", "o" }) do
            local found = entries(mode)
            assert(next(found), "no entries in mode " .. mode)
            for _, key in ipairs(dead[mode]) do
                check(not found[key], filetype, mode, key, "never works but is listed")
            end
            if mode == "n" then
                check(found["])"], filetype, mode, "]) is missing")
                check(found["]}"], filetype, mode, "]} is missing")
            end
            for key, label in pairs(sql_labels) do
                local actual = found[key] and found[key].desc
                -- SQL files don't map them in operator-pending mode
                if filetype == "sql" and mode ~= "o" then
                    check(actual == label, filetype, mode, key, "should say", label, "but says", tostring(actual))
                else
                    check(actual ~= label, filetype, mode, key, "has the SQL label:", label)
                end
            end
            for key, node in pairs(found) do
                if key:find("^[%[%]].") then
                    -- Command names and mapping code are one word or start with a symbol
                    local label = node.desc or ""
                    check(label:find("^%a+ %S"), filetype, mode, key, "has no label in words:", label)
                end
            end
        end
        if filetype == "text" then
            check(not entries("n")["]]"], "text n ]] is listed but not mapped")
        end
    end
    return problems
end

-- which-key loads after startup
vim.api.nvim_create_autocmd("VimEnter", {
    callback = vim.schedule_wrap(function()
        local ok, result = xpcall(run, debug.traceback)
        local problems = ok and result or { result }
        for _, problem in ipairs(problems) do
            io.stderr:write(problem .. "\n")
        end
        vim.cmd(#problems == 0 and "qall!" or "cquit 1")
    end),
})
