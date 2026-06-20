vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

require('config.options')
require('config.lsp')
require('config.keymaps')
require('config.autocmd')
require('plugins')
