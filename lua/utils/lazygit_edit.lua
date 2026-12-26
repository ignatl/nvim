-- Lazygit's edit command: nvim -l lazygit_edit.lua <path> [line]
-- Runs in a separate process and passes the file to the Neovim that lazygit was opened from
local path, line = vim.fs.abspath(arg[1]), tonumber(arg[2])
local parent = vim.fn.sockconnect("pipe", vim.env.NVIM, { rpc = true })
vim.rpcrequest(parent, "nvim_exec_lua", "require('utils').git.edit_from_lazygit(...)", { path, line })
