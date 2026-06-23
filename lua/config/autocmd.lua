vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op() end,
})

vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter' }, {
  desc = 'Sync buffer with external changes',
  callback = function()
    if vim.api.nvim_get_mode().mode ~= 'c' then
      vim.cmd('checktime')
    end
  end,
})
