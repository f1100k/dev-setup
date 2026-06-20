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

vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end

    if name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
      return
    end
  end,
})

-- Helper available to every plugin file: gh 'owner/repo' -> full GitHub URL.
function _G.gh(repo) return 'https://github.com/' .. repo end

-- Auto-load every other file in lua/plugins/ (one plugin per file).
-- Drop a new file in this folder and it gets required automatically.
local dir = vim.fn.stdpath 'config' .. '/lua/plugins'
for name, _ in vim.fs.dir(dir) do
  if name:match '%.lua$' and name ~= 'init.lua' then
    require('plugins.' .. name:gsub('%.lua$', ''))
  end
end
