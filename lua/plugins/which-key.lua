vim.pack.add {
  gh 'folke/which-key.nvim'
}

require('which-key').setup {
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  spec = {
    { '<leader>f', group = '[F]ind' },
    { '<leader>g', group = '[G]it' },
    { '<leader>s', group = '[S]earch',    mode = { 'n', 'v' }},
    { '<leader>t', group = '[T]oggle' },
    { 'gr',        group = 'LSP Actions', mode = { 'n' }},
  }
}
