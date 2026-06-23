-- Java via nvim-jdtls + autocmd (not vim.lsp.enable)
-- Requires: JDK 21+ to run eclipse.jdt.ls, Mason package `jdtls`, Python 3.9+

local M = {}

-- Google Java Style: IntelliJ XML is for IDEA; jdtls requires the Eclipse profile
-- (same rules, compatible format). Import layout mirrors intellij-java-google-style.xml.
local config_dir = vim.fn.stdpath 'config'
local eclipse_formatter = vim.fs.joinpath(config_dir, 'eclipse-java-google-style.xml')

local function mason_path(...)
  return vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', ...)
end

local function get_workspace_dir()
  local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ':p:h:t')
  if project_name == '' then
    project_name = 'default'
  end

  local workspace = vim.fs.joinpath(vim.fn.stdpath 'data', 'jdtls-workspace', project_name)
  vim.fn.mkdir(workspace, 'p')
  return workspace
end

local function get_runtimes()
  local runtimes = {}

  if vim.fn.executable '/usr/libexec/java_home' == 1 then
    for _, version in ipairs({ '21', '17', '11' }) do
      local home = vim.fn.system { '/usr/libexec/java_home', '-v', version }
      if vim.v.shell_error == 0 then
        home = vim.trim(home)
        if home ~= '' then
          runtimes[#runtimes + 1] = {
            name = 'JavaSE-' .. version,
            path = home,
          }
        end
      end
    end
  elseif vim.env.JAVA_HOME and vim.env.JAVA_HOME ~= '' then
    runtimes[#runtimes + 1] = {
      name = 'JavaSE-21',
      path = vim.env.JAVA_HOME,
    }
  end

  return runtimes
end

local function get_cmd()
  local cmd = { mason_path('bin', 'jdtls') }

  local lombok = mason_path('packages', 'jdtls', 'lombok.jar')
  if vim.uv.fs_stat(lombok) then
    cmd[#cmd + 1] = '--jvm-arg=-javaagent:' .. lombok
  end

  cmd[#cmd + 1] = '-data'
  cmd[#cmd + 1] = get_workspace_dir()

  return cmd
end

local function get_capabilities()
  local ok, blink = pcall(require, 'blink.cmp')
  if ok and blink.get_lsp_capabilities then
    return blink.get_lsp_capabilities()
  end

  return vim.lsp.protocol.make_client_capabilities()
end

local function build_config()
  local runtimes = get_runtimes()
  local java_settings = {
    eclipse = { downloadSources = true },
    maven = { downloadSources = true },
    implementationCodeLens = 'all',
    referencesCodeLens = { enabled = true },
    references = { includeDecompiledSources = true },
    signatureHelp = { enabled = true },
    format = {
      enabled = true,
      insertSpaces = true,
      tabSize = 4,
      settings = {
        url = vim.uri_from_fname(eclipse_formatter),
        profile = 'GoogleStyle',
      },
    },
    completion = {
      -- static imports, blank line, then the rest (IMPORT_LAYOUT_TABLE in intellij xml)
      importOrder = { '#', '' },
    },
    sources = {
      organizeImports = {
        -- CLASS_COUNT / NAMES_COUNT_TO_USE_IMPORT_ON_DEMAND = 999
        starThreshold = 999,
        staticStarThreshold = 999,
      },
    },
    saveActions = {
      organizeImports = true,
    },
    cleanup = {
      actions = { 'organizeImports' },
    },
    inlayHints = {
      parameterNames = { enabled = 'all' },
    },
  }

  if #runtimes > 0 then
    java_settings.configuration = { runtimes = runtimes }
  end

  return {
    name = 'jdtls',
    cmd = get_cmd(),
    root_dir = vim.fs.root(0, {
      'gradlew',
      'mvnw',
      'pom.xml',
      'build.gradle',
      'build.gradle.kts',
      'settings.gradle',
      'settings.gradle.kts',
      '.git',
    }),
    capabilities = get_capabilities(),
    settings = { java = java_settings },
    init_options = { bundles = {} },
  }
end

function M.setup()
  vim.pack.add { gh 'mfussenegger/nvim-jdtls' }

  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('jdtls-start', { clear = true }),
    pattern = 'java',
    callback = function()
      vim.opt_local.expandtab = true
      vim.opt_local.tabstop = 4
      vim.opt_local.softtabstop = 4
      vim.opt_local.shiftwidth = 4

      require('jdtls').start_or_attach(build_config())
    end,
  })

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('jdtls-attach', { clear = true }),
    callback = function(event)
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if not client or client.name ~= 'jdtls' then
        return
      end

      local buf = event.buf
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = buf, desc = 'Java: ' .. desc })
      end

      map('<leader>co', require('jdtls').organize_imports, '[C]ode [O]rganize imports')
      map('<leader>cv', require('jdtls').extract_variable, '[C]ode extract [V]ariable')
      map('<leader>cv', function()
        require('jdtls').extract_variable(true)
      end, '[C]ode extract [V]ariable', 'v')
      map('<leader>cc', require('jdtls').extract_constant, '[C]ode extract [C]onstant')
      map('<leader>cc', function()
        require('jdtls').extract_constant(true)
      end, '[C]ode extract [C]onstant', 'v')
      map('<leader>cm', function()
        require('jdtls').extract_method(true)
      end, '[C]ode extract [M]ethod', 'v')
    end,
  })
end

return M
