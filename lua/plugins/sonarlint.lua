-- SonarQube for Java/Maven via sonarlint.nvim (connected mode + Maven CLI)
-- Requires: Mason `sonarlint-language-server`, SONAR_TOKEN, jdtls for Java classpath

vim.pack.add { 'https://gitlab.com/schrieveslaach/sonarlint.nvim.git' }

local CONNECTION_ID = 'corporate'
local mason_share = vim.fs.joinpath(vim.fn.stdpath 'data', 'mason', 'share', 'sonarlint-analyzers')

local function read_project_binding(root)
  if not root then
    return nil
  end

  local path = vim.fs.joinpath(root, '.sonarlint', 'connectedMode.json')
  if not vim.uv.fs_stat(path) then
    return nil
  end

  local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), '\n'))
  if not ok or type(data) ~= 'table' then
    return nil
  end

  return data
end

local function maven_executable(root)
  local mvnw = vim.fs.joinpath(root, 'mvnw')
  if vim.uv.fs_stat(mvnw) then
    return './mvnw'
  end
  if vim.fn.executable 'mvn' == 1 then
    return 'mvn'
  end
  return nil
end

local function run_sonar_maven()
  local root = vim.fs.root(0, { 'pom.xml', 'mvnw', '.git' })
  if not root then
    vim.notify('Não encontrado projeto Maven (pom.xml/mvnw).', vim.log.levels.ERROR)
    return
  end

  local token = vim.env.SONAR_TOKEN
  if not token or token == '' then
    vim.notify('SONAR_TOKEN não definido.', vim.log.levels.ERROR)
    return
  end

  local binding = read_project_binding(root)
  local url = binding and binding.sonarQubeUri or vim.env.SONAR_HOST_URL
  if not url or url == '' then
    vim.notify(
      'URL SonarQube não encontrada (.sonarlint/connectedMode.json ou SONAR_HOST_URL).',
      vim.log.levels.ERROR
    )
    return
  end

  local mvn = maven_executable(root)
  if not mvn then
    vim.notify('Maven não encontrado (mvnw ou mvn).', vim.log.levels.ERROR)
    return
  end

  local cmd = string.format(
    '%s clean verify org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.host.url=%s -Dsonar.token=%s',
    mvn,
    vim.fn.shellescape(url),
    vim.fn.shellescape(token)
  )

  Snacks.terminal.open(cmd, { cwd = root, interactive = false })
end

-- Corporate HTTP proxy (uncomment and adjust if needed):
-- local proxy_cmd = {
--   'java',
--   '-Dhttps.proxyHost=proxy.example.com',
--   '-Dhttps.proxyPort=8080',
--   '-jar', ... -- see sonarlint.nvim doc/config.md
-- }

require('sonarlint').setup {
  connected = {
    get_credentials = function(_client_id, _url)
      local token = vim.env.SONAR_TOKEN
      if not token or token == '' then
        vim.notify('SONAR_TOKEN não definido — SonarLint rodará em modo standalone.', vim.log.levels.WARN)
        return vim.NIL
      end
      return token
    end,
  },
  server = {
    cmd = {
      'sonarlint-language-server',
      '-stdio',
      '-analyzers',
      vim.fs.joinpath(mason_share, 'sonarjava.jar'),
    },
    settings = {
      sonarlint = {
        connectedMode = {
          connections = {
            sonarqube = {},
          },
        },
      },
    },
    before_init = function(params, config)
      local binding = read_project_binding(params.rootPath)
      if not binding then
        return
      end

      local server_url = binding.sonarQubeUri
      local project_key = binding.projectKey
      if not server_url or not project_key then
        return
      end

      config.settings.sonarlint.connectedMode.connections.sonarqube = {
        {
          connectionId = CONNECTION_ID,
          serverUrl = server_url,
          disableNotifications = true,
        },
      }
      config.settings.sonarlint.connectedMode.project = {
        connectionId = CONNECTION_ID,
        projectKey = project_key,
      }
    end,
  },
  filetypes = { 'java' },
}

vim.api.nvim_create_user_command('SonarMaven', run_sonar_maven, { desc = 'Run Maven SonarQube analysis' })

vim.api.nvim_create_user_command('SonarLintRules', function()
  require('sonarlint.rules').list_all_rules()
end, { desc = 'List SonarLint rules' })

vim.keymap.set('n', '<leader>cs', run_sonar_maven, { desc = '[C]ode [S]onar Maven' })
