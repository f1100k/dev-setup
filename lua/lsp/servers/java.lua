-- JDK major version used to run jdtls (must be 21+).
local JDTLS_JAVA_MAJOR = 25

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

local function java_home_for(version)
  if vim.fn.executable '/usr/libexec/java_home' ~= 1 then
    return nil
  end

  local home = vim.fn.system { '/usr/libexec/java_home', '-v', version }
  if vim.v.shell_error ~= 0 then
    return nil
  end

  home = vim.trim(home)
  if home == '' then
    return nil
  end

  return home
end

local function sdkman_java_homes()
  local homes = {}
  local sdkman_java = vim.fs.joinpath(vim.env.HOME, '.sdkman', 'candidates', 'java')
  local handle = vim.uv.fs_scandir(sdkman_java)
  if not handle then
    return homes
  end

  while true do
    local name, typ = vim.uv.fs_scandir_next(handle)
    if not name then
      break
    end

    if typ == 'directory' and name ~= 'current' then
      local major = name:match('^(%d+)')
      if major then
        homes[#homes + 1] = {
          major = tonumber(major),
          path = vim.fs.joinpath(sdkman_java, name),
        }
      end
    end
  end

  table.sort(homes, function(a, b)
    return a.major > b.major
  end)

  return homes
end

--- JDK to run jdtls (independent of JAVA_HOME used for builds).
local function get_java_executable()
  local explicit = vim.env.JDTLS_JAVA_HOME or vim.env.JAVA_EXECUTABLE
  if explicit and explicit ~= '' then
    local java_bin = vim.fs.joinpath(explicit, 'bin', 'java')
    if vim.fn.executable(java_bin) == 1 then
      return java_bin
    end
    if vim.fn.executable(explicit) == 1 then
      return explicit
    end
  end

  local version = tostring(JDTLS_JAVA_MAJOR)

  local home = java_home_for(version)
  if home then
    local java_bin = vim.fs.joinpath(home, 'bin', 'java')
    if vim.fn.executable(java_bin) == 1 then
      return java_bin
    end
  end

  for _, runtime in ipairs(sdkman_java_homes()) do
    if runtime.major == JDTLS_JAVA_MAJOR then
      local java_bin = vim.fs.joinpath(runtime.path, 'bin', 'java')
      if vim.fn.executable(java_bin) == 1 then
        return java_bin
      end
    end
  end

  vim.notify(
    ('jdtls: JDK %d não encontrado. Instale ou defina JDTLS_JAVA_HOME.'):format(JDTLS_JAVA_MAJOR),
    vim.log.levels.ERROR
  )

  return nil
end

local function java_major_from_home(home)
  local resolved = vim.fn.resolve(home)
  local major = resolved:match('java/(%d+)')
  if major then
    return major
  end

  local java_bin = vim.fs.joinpath(home, 'bin', 'java')
  if vim.fn.executable(java_bin) ~= 1 then
    return nil
  end

  local out = vim.fn.system { java_bin, '-version' }
  return out:match('version "(%d+)')
end

local function get_runtimes()
  local runtimes = {}
  local seen = {}

  local function add_runtime(major, path)
    if not major or not path or path == '' or seen[path] then
      return
    end

    seen[path] = true
    runtimes[#runtimes + 1] = {
      name = 'JavaSE-' .. major,
      path = path,
    }
  end

  for _, version in ipairs({ '21', '17', '11' }) do
    local home = java_home_for(version)
    if home then
      add_runtime(version, home)
    end
  end

  for _, runtime in ipairs(sdkman_java_homes()) do
    add_runtime(tostring(runtime.major), runtime.path)
  end

  if vim.env.JAVA_HOME and vim.env.JAVA_HOME ~= '' then
    local major = java_major_from_home(vim.env.JAVA_HOME)
    add_runtime(major, vim.env.JAVA_HOME)
  end

  return runtimes
end

local function get_cmd()
  local cmd = { mason_path('bin', 'jdtls') }

  local java_executable = get_java_executable()
  if not java_executable then
    vim.notify(
      'jdtls precisa de JDK 21+. Defina JDTLS_JAVA_HOME ou instale Java 21+ (sdkman/brew).',
      vim.log.levels.ERROR
    )
  else
    cmd[#cmd + 1] = '--java-executable=' .. java_executable
  end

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
