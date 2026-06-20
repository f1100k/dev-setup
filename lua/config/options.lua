local option = vim.o

option.number = true
option.relativenumber = true
option.mouse = 'a'
option.showmode = true
option.ignorecase = true
option.smartcase = true
option.timeoutlen = 300
option.splitright = true
option.inccommand = 'split'
option.cursorline = false
option.confirm = true

vim.schedule(function() option.clipboard = 'unnamedplus' end)
