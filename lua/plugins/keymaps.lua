-- Every keymap that uses a plugin

vim.keymap.set("n", "]w", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next occurrence" })
vim.keymap.set("n", "[w", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Previous occurrence" })

vim.keymap.set("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", function() Snacks.picker.grep() end, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fr", function() Snacks.picker.resume() end, { desc = "Reopen last picker" })
vim.keymap.set("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "List open buffers" })
vim.keymap.set("n", "<leader>fd", function() Snacks.picker.diagnostics() end, { desc = "List diagnostics" })
vim.keymap.set("n", "<leader>fn", function() Snacks.picker.notifications() end, { desc = "Notification history" })
vim.keymap.set("n", "<leader>fh", function() Snacks.picker.git_diff() end, { desc = "List git hunks" })
vim.keymap.set("n", "<leader>fk", function() Snacks.picker.keymaps() end, { desc = "List keymaps" })
vim.keymap.set("n", "<leader>ft", function() Snacks.picker.todo_comments() end, { desc = "List TODO comments" })

-- toggle_float rather than open_float, so pressing it inside oil doesn't stack a second float
vim.keymap.set("n", "<leader>e", function() require("oil").toggle_float(nil, { preview = {} }) end, { desc = "File explorer" })

-- Only where a server supports them, so the built-in gd and gD keep working in other files
Snacks.keymap.set("n", "gd", function() Snacks.picker.lsp_definitions() end, { lsp = { method = "textDocument/definition" }, desc = "Go to definition" })
Snacks.keymap.set("n", "gD", function() Snacks.picker.lsp_declarations() end, { lsp = { method = "textDocument/declaration" }, desc = "Go to declaration" })
vim.keymap.set("n", "grr", function() Snacks.picker.lsp_references() end, { desc = "List references" })
vim.keymap.set("n", "grt", function() Snacks.picker.lsp_type_definitions() end, { desc = "Go to type definition" })
vim.keymap.set("n", "gri", function() Snacks.picker.lsp_implementations() end, { desc = "Go to implementation" })
vim.keymap.set("n", "grc", function() Snacks.picker.lsp_incoming_calls() end, { desc = "List callers" })
vim.keymap.set("n", "gO", function() Snacks.picker.lsp_symbols({ auto_confirm = true }) end, { desc = "List functions and classes in the file" })

vim.keymap.set("n", "<leader>ci", function()
    vim.lsp.buf.code_action({ context = { only = { "source.organizeImports.ruff" }, diagnostics = {} }, apply = true })
end, { desc = "Sort imports" })
vim.keymap.set({ "n", "x" }, "<leader>cf", function() require("conform").format() end, { desc = "Format file or selection" })
vim.keymap.set("n", "<leader>cl", "<Cmd>checkhealth vim.lsp<CR>", { desc = "Show LSP info" })

local gitsigns = require("gitsigns")
local function hunk_jump(key, direction)
    return function()
        if vim.wo.diff then
            vim.cmd.normal({ vim.v.count1 .. key, bang = true })
        else
            gitsigns.nav_hunk(direction)
        end
    end
end
local function selected_lines()
    return { vim.fn.line("."), vim.fn.line("v") }
end
vim.keymap.set("n", "]c", hunk_jump("]c", "next"), { desc = "Next hunk" })
vim.keymap.set("n", "[c", hunk_jump("[c", "prev"), { desc = "Previous hunk" })
vim.keymap.set("n", "<leader>gp", function() gitsigns.preview_hunk_inline() end, { desc = "Show old version of the hunk" })
vim.keymap.set("n", "<leader>gh", function() gitsigns.stage_hunk() end, { desc = "Stage or unstage hunk" })
vim.keymap.set("x", "<leader>gh", function() gitsigns.stage_hunk(selected_lines()) end, { desc = "Stage or unstage selected lines" })
vim.keymap.set("n", "<leader>gr", function() gitsigns.reset_hunk() end, { desc = "Discard hunk" })
vim.keymap.set("x", "<leader>gr", function() gitsigns.reset_hunk(selected_lines()) end, { desc = "Discard selected lines" })
vim.keymap.set("n", "<leader>gs", function()
    local hunks = gitsigns.get_hunks()
    if hunks and #hunks == 0 then
        gitsigns.reset_buffer_index()
    else
        gitsigns.stage_buffer()
    end
end, { desc = "Stage or unstage file" })
vim.keymap.set("n", "<leader>gb", function() gitsigns.blame_line({ full = true }) end, { desc = "Blame line" })
vim.keymap.set("n", "<leader>gB", function() gitsigns.blame() end, { desc = "Blame file" })
vim.keymap.set("n", "<leader>go", function() require("utils").git.open_line_commit() end, { desc = "Open file at the commit of this line" })

-- Without arguments CodeDiff also closes an open diff view
vim.keymap.set("n", "<leader>gd", "<Cmd>CodeDiff<CR>", { desc = "Diff uncommitted changes" })
vim.keymap.set("n", "<leader>gm", function() require("utils").git.diff_branch() end, { desc = "Diff against the main branch" })
vim.keymap.set("n", "<leader>gf", "<Cmd>CodeDiff history %<CR>", { desc = "File history" })
vim.keymap.set("n", "<leader>gl", "<Cmd>CodeDiff history<CR>", { desc = "Repo history" })
vim.keymap.set("n", "<leader>gg", function() Snacks.lazygit() end, { desc = "Open lazygit" })
vim.keymap.set({ "n", "x" }, "<leader>gy", function() require("utils").git.copy_link() end, { desc = "Copy link to the line or selection" })
vim.keymap.set({ "n", "x" }, "<leader>gx", function() require("utils").git.link(vim.ui.open) end, { desc = "Open line or selection in the browser" })

vim.keymap.set("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Close buffer, keep windows" })
