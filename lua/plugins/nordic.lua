local M = {}

function M.setup()
  require('nordic').setup {
    on_palette = function(palette) end,
    after_palette = function(palette) end,
    on_highlight = function(highlights, palette) end,
    bold_keywords = false,
    italic_comments = true,
    transparent = {
      bg = false,
      float = false,
    },
    bright_border = false,
    reduced_blue = true,
    swap_backgrounds = false,
    cursorline = {
      bold = false,
      bold_number = true,
      theme = 'dark',
      blend = 0.85,
    },
    visual = {
      bold = false,
      bold_number = true,
      theme = 'dark',
      blend = 0.85,
    },
    noice = { style = 'classic' },
    telescope = { style = 'flat' },
    leap = { dim_backdrop = false },
    ts_context = { dark_background = true },
  }
end

vim.pack.add {
  gh 'AlexvZyl/nordic.nvim',
}

local ok, err = pcall(M.setup)
if not ok then
  vim.notify('Nordic setup deferred until plugin install completes: ' .. err, vim.log.levels.WARN)
end

return M
