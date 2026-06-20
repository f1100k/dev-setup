vim.pack.add {
  gh 'folke/snacks.nvim'
}

require('snacks').setup {
  -- refer to https://github.com/folke/snacks.nvim for all options
  bigfile = { enabled = false },
  dashboard = { enabled = false },
  explorer = { enabled = true },
  indent = { enabled = false },
  input = { enabled = false },
  picker = { enabled = true },
  notifier = { enabled = false },
  quickfile = { enabled = false },
  scope = { enabled = false },
  scroll = { enabled = false },
  statuscolumn = { enabled = false },
  words = { enabled = false },
}
