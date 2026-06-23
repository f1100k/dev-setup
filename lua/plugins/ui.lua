vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
require('guess-indent').setup {}

vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
require('gitsigns').setup {
  signs = vim.g.have_nerd_font and {
    add = { text = '│' },
    change = { text = '│' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
  } or {
    add = { text = '+' },
    change = { text = '~' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
  },
  on_attach = function(bufnr)
    local gs = require 'gitsigns'

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end

    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gs.nav_hunk 'next'
      end
    end, '[H]unk next')

    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gs.nav_hunk 'prev'
      end
    end, '[H]unk previous')

    map('n', '<leader>hs', gs.stage_hunk, '[H]unk [S]tage')
    map('n', '<leader>hr', gs.reset_hunk, '[H]unk [R]eset')
    map('v', '<leader>hs', gs.stage_hunk, '[H]unk [S]tage')
    map('v', '<leader>hr', gs.reset_hunk, '[H]unk [R]eset')
    map('n', '<leader>hp', gs.preview_hunk, '[H]unk [P]review')
    map('n', '<leader>hi', gs.preview_hunk_inline, '[H]unk [I]nline preview')
    map('n', '<leader>hb', function() gs.blame_line { full = true } end, '[H]unk [B]lame line')
    map('n', '<leader>hd', gs.diffthis, '[H]unk [D]iff')
    map('n', '<leader>hD', function() gs.diffthis '~' end, '[H]unk [D]iff against HEAD')
    map('n', '<leader>htb', gs.toggle_current_line_blame, '[H]unk [T]oggle line [B]lame')
    map('n', '<leader>hu', gs.undo_stage_hunk, '[H]unk [U]ndo stage')
  end,
}

vim.pack.add { gh 'folke/todo-comments.nvim' }
require('todo-comments').setup { signs = false }

vim.pack.add { gh 'nvim-mini/mini.nvim' }

if vim.g.have_nerd_font then
  require('mini.icons').setup()
  MiniIcons.mock_nvim_web_devicons()
end

require('mini.ai').setup {
  mappings = {
    around_next = 'aa',
    inside_next = 'ii',
  },
  n_lines = 500,
}

require('mini.surround').setup()

local statusline = require 'mini.statusline'
statusline.setup { use_icons = vim.g.have_nerd_font }
---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function()
  return '%2l:%-2v'
end
