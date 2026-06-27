vim.pack.add {
  gh 'OXY2DEV/markview.nvim',
  gh 'selimacerbas/live-server.nvim',
  gh 'selimacerbas/markdown-preview.nvim',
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

require('markdown_preview').setup {
  default_theme = 'dark',
  auto_refresh = true,
  scroll_sync = true,
  open_browser = true,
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
