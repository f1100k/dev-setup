vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
require('luasnip').setup {}

vim.pack.add { gh 'rafamadriz/friendly-snippets' }
require('luasnip.loaders.from_vscode').lazy_load()
require('luasnip.loaders.from_vscode').lazy_load { filetypes = { 'markdown' } }

local ls = require 'luasnip'
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

ls.add_snippets('markdown', {
  s({ trig = 'cb', desc = 'Code block' }, {
    t '```',
    i(1, 'lang'),
    t { '', '' },
    i(2, 'code'),
    t { '', '```' },
    i(0),
  }),
  s({ trig = 'callout', desc = 'Callout block' }, {
    t '> [!',
    i(1, 'NOTE'),
    t ']',
    t { '', '> ' },
    i(0, 'content'),
  }),
  s({ trig = 'todo', desc = 'Todo checkbox' }, {
    t '- [ ] ',
    i(1, 'task'),
  }),
  s({ trig = 'done', desc = 'Done checkbox' }, {
    t '- [x] ',
    i(1, 'task'),
  }),
  s({ trig = 'frontmatter', desc = 'YAML frontmatter' }, {
    t '---',
    t { '', 'title: ' },
    i(1, 'Title'),
    t { '', 'date: ' },
    i(2, os.date '%Y-%m-%d'),
    t { '', '---', '' },
    i(0),
  }),
})

vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
require('blink.cmp').setup {
  keymap = { preset = 'default' },
  appearance = { nerd_font_variant = 'mono' },
  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
    menu = {
      auto_show = function(ctx)
        return ctx.filetype == 'markdown' or ctx.mode == 'cmdline'
      end,
    },
  },
  sources = {
    default = { 'lsp', 'path', 'snippets' },
    per_filetype = {
      markdown = { 'lsp', 'snippets', 'path' },
    },
    providers = {
      lsp = { score_offset = 0 },
      snippets = { score_offset = 1 },
    },
  },
  snippets = { preset = 'luasnip' },
  fuzzy = { implementation = 'lua' },
  signature = { enabled = true },
}
