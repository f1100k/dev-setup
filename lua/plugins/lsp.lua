vim.pack.add {
  gh 'j-hui/fidget.nvim',
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

require('fidget').setup {}

---@type table<string, vim.lsp.Config>
local servers = vim.tbl_deep_extend(
  'force',
  {},
  require 'lsp.servers.lua',
  require 'lsp.servers.web',
  require 'lsp.servers.markdown'
)

require('mason').setup {}

local ensure_installed = vim.tbl_keys(servers)
vim.list_extend(ensure_installed, {
  'jdtls',
  'prettier',
  'sonarlint-language-server',
})

require('mason-tool-installer').setup { ensure_installed = ensure_installed }

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = { source = 'if_many', spacing = 2 },
  virtual_lines = false,
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float {
        bufnr = bufnr,
        scope = 'cursor',
        focus = false,
      }
    end,
  },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  } or {},
}

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local buf = event.buf

    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    local function snacks_map(keys, method, picker, desc)
      vim.keymap.set('n', keys, function()
        local clients = vim.lsp.get_clients { bufnr = buf, method = method }
        if #clients == 0 then
          vim.notify(
            ('Nenhum LSP suporta %s neste buffer. Aguarde a indexação ou verifique :LspInfo'):format(desc),
            vim.log.levels.WARN
          )
          return
        end
        picker()
      end, { buffer = buf, desc = 'LSP: ' .. desc })
    end

    local peek_opts = {
      auto_confirm = false,
      layout = { preset = 'ivy_split' },
      main = { current = true },
      jump = { tagstack = true, reuse_win = true },
      ---@param picker snacks.Picker
      on_show = function(picker)
        if picker:list_count() > 0 then
          picker.list:select(1)
          picker:show_preview()
        end
      end,
    }

    local function peek_map(keys, method, picker, desc)
      vim.keymap.set('n', keys, function()
        local clients = vim.lsp.get_clients { bufnr = buf, method = method }
        if #clients == 0 then
          vim.notify(
            ('Nenhum LSP suporta %s neste buffer. Aguarde a indexação ou verifique :LspInfo'):format(desc),
            vim.log.levels.WARN
          )
          return
        end
        picker(peek_opts)
      end, { buffer = buf, desc = 'LSP: ' .. desc })
    end

    snacks_map('grr', 'textDocument/references', function()
      Snacks.picker.lsp_references()
    end, '[G]oto [R]eferences')
    snacks_map('gri', 'textDocument/implementation', function()
      Snacks.picker.lsp_implementations()
    end, '[G]oto [I]mplementation')
    snacks_map('grd', 'textDocument/definition', function()
      Snacks.picker.lsp_definitions()
    end, '[G]oto [D]efinition')
    snacks_map('gi', 'textDocument/implementation', function()
      Snacks.picker.lsp_implementations()
    end, '[G]oto [I]mplementation')
    snacks_map('gd', 'textDocument/definition', function()
      Snacks.picker.lsp_definitions()
    end, '[G]oto [D]efinition')
    snacks_map('grt', 'textDocument/typeDefinition', function()
      Snacks.picker.lsp_type_definitions()
    end, '[G]oto [T]ype Definition')

    peek_map('gpd', 'textDocument/definition', Snacks.picker.lsp_definitions, '[P]eek [D]efinition')
    peek_map('gpr', 'textDocument/references', Snacks.picker.lsp_references, '[P]eek [R]eferences')
    peek_map('gpi', 'textDocument/implementation', Snacks.picker.lsp_implementations, '[P]eek [I]mplementation')
    peek_map('gpt', 'textDocument/typeDefinition', Snacks.picker.lsp_type_definitions, '[P]eek [T]ype Definition')

    vim.keymap.set('n', 'gO', function()
      Snacks.picker.lsp_symbols()
    end, { buffer = buf, desc = 'LSP: Open document symbols' })

    vim.keymap.set('n', 'gW', function()
      Snacks.picker.lsp_workspace_symbols()
    end, { buffer = buf, desc = 'LSP: Open workspace symbols' })

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })

      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
        callback = function(event2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = event2.buf }
        end,
      })
    end

    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
      end, '[T]oggle inlay [H]ints')
    end
  end,
})

require('lsp.servers.java').setup()
