local format_on_save_filetypes = {
  java = false,
  javascript = false,
  javascriptreact = false,
  typescript = false,
  typescriptreact = false,
  json = true,
  jsonc = true,
  css = true,
  html = true,
  markdown = false,
}

vim.pack.add { gh 'stevearc/conform.nvim' }
require('conform').setup {
  notify_on_error = false,
  format_on_save = function(bufnr)
    if format_on_save_filetypes[vim.bo[bufnr].filetype] then
      local lsp_format = vim.bo[bufnr].filetype == 'java' and 'fallback' or 'never'
      return { timeout_ms = 5000, lsp_format = lsp_format }
    end
    return nil
  end,
  default_format_opts = {
    lsp_format = 'fallback',
  },
  formatters_by_ft = {
    javascript = { 'prettier' },
    javascriptreact = { 'prettier' },
    typescript = { 'prettier' },
    typescriptreact = { 'prettier' },
    json = { 'prettier' },
    jsonc = { 'prettier' },
    css = { 'prettier' },
    html = { 'prettier' },
    markdown = { 'prettier' },
    lua = { 'stylua' },
  },
}
