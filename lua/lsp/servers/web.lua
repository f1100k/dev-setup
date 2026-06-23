-- React / TypeScript / JavaScript stack

local inlay_hints = {
  includeInlayParameterNameHints = 'all',
  includeInlayFunctionParameterTypeHints = true,
  includeInlayVariableTypeHints = true,
  includeInlayPropertyDeclarationTypeHints = true,
  includeInlayFunctionLikeReturnTypeHints = true,
}

return {
  ts_ls = {
    settings = {
      typescript = { inlayHints = inlay_hints },
      javascript = { inlayHints = inlay_hints },
    },
  },

  html = {},

  cssls = {},

  jsonls = {},

  eslint = {
    settings = {
      workingDirectories = { mode = 'auto' },
    },
  },
}
