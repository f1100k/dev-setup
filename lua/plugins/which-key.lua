vim.pack.add {
  gh 'folke/which-key.nvim',
}

require('which-key').setup {
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  spec = {
    { '<leader>f', group = '[F]ind' },
    { '<leader>g', group = '[G]it' },
    { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
    { '<leader>c', group = '[C]ode', mode = { 'n', 'v' } },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
    { '<leader>m', group = '[M]arkdown', mode = { 'n' } },
    { '<leader>t', group = '[T]oggle' },
    { 'gr', group = 'LSP Actions', mode = { 'n' } },
    { 'gp', group = 'LSP Peek', mode = { 'n' } },
  },
}
