vim.loader.enable()

if vim.fn.has 'termguicolors' == 1 then
  vim.o.termguicolors = true
end

local option = vim.o

option.number = true
option.relativenumber = true
option.mouse = 'a'
option.showmode = false
option.ignorecase = true
option.smartcase = true
option.timeoutlen = 300
option.splitright = true
option.splitbelow = true
option.splitkeep = 'screen'
option.inccommand = 'split'
option.cursorline = true
option.confirm = true
option.breakindent = true
option.undofile = true
vim.opt.undodir = vim.fn.stdpath 'state' .. '/undo'
option.signcolumn = 'yes'
option.updatetime = 250
option.scrolloff = 10
option.list = true
option.autoread = true

vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.schedule(function() option.clipboard = 'unnamedplus' end)
