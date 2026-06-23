-- Build hook: runs when vim.pack installs/updates a plugin that needs compiling.
local function run_build(name, cmd, cwd)
  local result = vim.system(cmd, { cwd = cwd }):wait()
  if result.code ~= 0 then
    local stderr = result.stderr or ''
    local stdout = result.stdout or ''
    local output = stderr ~= '' and stderr or stdout
    if output == '' then output = 'No output from build command.' end
    vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
  end
end

local function apply_colorscheme()
  local ok, err = pcall(vim.cmd.colorscheme, 'nordic')
  if not ok then
    vim.notify('Failed to load nordic colorscheme: ' .. err, vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end

    if name == 'LuaSnip' then
      if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then
        run_build(name, { 'make', 'install_jsregexp' }, ev.data.path)
      end
      return
    end

    if name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
      return
    end

    if name == 'nordic.nvim' then
      if not ev.data.active then vim.cmd.packadd 'nordic.nvim' end
      require('plugins.nordic').setup()
      apply_colorscheme()
      return
    end
  end,
})

-- Helper available to every plugin file: gh 'owner/repo' -> full GitHub URL.
function _G.gh(repo) return 'https://github.com/' .. repo end

-- Auto-load every other file in lua/plugins/ (one plugin per file).
-- nordic.nvim is loaded last so its highlights win over other plugins.
local dir = vim.fn.stdpath 'config' .. '/lua/plugins'
local files = {}
for name, _ in vim.fs.dir(dir) do
  if name:match '%.lua$' and name ~= 'init.lua' then
    files[#files + 1] = name
  end
end
table.sort(files, function(a, b)
  if a == 'nordic.lua' then return false end
  if b == 'nordic.lua' then return true end
  return a < b
end)

for _, name in ipairs(files) do
  require('plugins.' .. name:gsub('%.lua$', ''))
end

-- Re-apply after all plugins so nothing overrides the theme.
vim.schedule(apply_colorscheme)
