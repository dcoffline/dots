-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- stolen from omarchy defaults (2026-12-01)
vim.opt.relativenumber = true
vim.g.autoformat = false
vim.rocks.enabled = false
require("config.remote_clipboard").setup()
vim.opt.scrolloff = 4
