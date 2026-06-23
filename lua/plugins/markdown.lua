vim.pack.add {
  gh 'OXY2DEV/markview.nvim',
}

require('markview').setup {
  preview = {
    icon_provider = 'internal',

    -- Render preview in normal/command modes; reveal raw markdown on the
    -- cursor line while editing (hybrid mode).
    modes = { 'n', 'no', 'c' },
    hybrid_modes = { 'i' },
    linewise_hybrid_mode = true,

    -- `gx` opens the link under the cursor (works on concealed hyperlinks).
    map_gx = true,

    filetypes = { 'markdown' },
  },
}

-- markview conceals long URLs (showing only the label + icon), so `nowrap`
-- keeps lines compact instead of wrapping huge GitLab links across rows.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('markdown-view', { clear = true }),
  pattern = 'markdown',
  callback = function()
    vim.opt_local.wrap = false
  end,
})
