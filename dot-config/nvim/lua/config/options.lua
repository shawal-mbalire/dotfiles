-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

vim.opt.mouse = ""
vim.opt.title = true
vim.opt.winborder = "rounded"

-- Pin shell to bash so plugins executing POSIX commands work when the login shell is Nushell
local bash = vim.fn.exepath("bash")
vim.o.shell = bash ~= "" and bash or "/bin/bash"
vim.o.shellcmdflag = "-c"

-- Always use cwd as root, never detect project root
vim.g.root_spec = { "cwd" }

-- Match explicit telescope extra in lua/config/lazy.lua
vim.g.lazyvim_picker = "telescope"
