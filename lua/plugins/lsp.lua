vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
}

-- Per-server overrides. Anything not listed here uses nvim-lspconfig's defaults.
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = {
        checkThirdParty = false,
        -- Pull in the full runtime + plugin files so `vim`, `Snacks`, etc. resolve.
        library = vim.api.nvim_get_runtime_file('', true),
      },
      diagnostics = { globals = { 'vim', 'Snacks', 'gh' } },
      completion = { callSnippet = 'Replace' },
    },
  },
})

require('mason').setup()
require('mason-lspconfig').setup {
  ensure_installed = { 'lua_ls', 'ts_ls' },
  -- automatic_enable (default) calls vim.lsp.enable() for every installed server.
}

vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  virtual_text = { source = 'if_many', spacing = 2 },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  } or {},
}

-- Buffer-local keymaps, set only once a server attaches.
-- Neovim 0.11+ already provides defaults under `gr`: grn (rename), gra (code
-- action), grr (references), gri (implementation), grt (type def), gO (symbols),
-- plus K (hover) and <C-s> (signature help). We just add what's missing.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, fn, desc)
      vim.keymap.set('n', keys, fn, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('grd', vim.lsp.buf.definition, '[G]oto [D]efinition')
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    -- Toggle inlay hints if the server supports them.
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/inlayHint') then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
      end, '[T]oggle inlay [H]ints')
    end
  end,
})
