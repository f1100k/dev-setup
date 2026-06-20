local keymaps = {
  { 'n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' }},
  { 'n', '<leader>%', '<cmd>so $MYVIMRC<CR>', { desc = 'Reload config' }},
  { 'n', '<leader>,', function() Snacks.picker.buffers() end, { desc = 'Show active buffers' }},

  -- windows
  { 'n', '<leader>e', function() Snacks.explorer() end, { desc = 'Show explorer' }},

  -- split navigation
  { 'n', '<C-h>', '<C-w><C-h>', { desc = 'Go to left window' }},
  { 'n', '<C-l>', '<C-w><C-l>', { desc = 'Go to right window' }},
  { 'n', '<C-j>', '<C-w><C-j>', { desc = 'Go to lower window' }},
  { 'n', '<C-k>', '<C-w><C-k>', { desc = 'Go to upper window' }},

  -- find
  { 'n', '<leader>fb', function() Snacks.picker.buffers() end, { desc = '[F]ind [B]uffers' }},
  { 'n', '<leader>fp', function() Snacks.picker.projects() end, { desc = '[F]ind [P]rojects' }},
  { 'n', '<leader>fr', function() Snacks.picker.recent() end, { desc = '[F]ind [R]ecent files' }},

  -- search
  { 'n', '<leader>sf', function() Snacks.picker.files() end, { desc = '[S]earch [F]iles' }},
  { 'n', '<leader>sk', function() Snacks.picker.keymaps() end, { desc = '[S]earch [K]eymaps' }},
  { 'n', '<leader>sh', function() Snacks.picker.help() end, { desc = '[S]earch [H]elp' }},
  { 'n', '<leader>sd', function() Snacks.picker.diagnostics() end, { desc = '[S]earch [D]iagnostics' }},
  { 'n', '<leader>sg', function() Snacks.picker.grep() end, { desc = '[S]earch by [G]rep' }},

  -- git
  { 'n', '<leader>gb', function() Snacks.picker.git_branches() end, { desc = '[G]it [B]ranches' }},
  { 'n', '<leader>gs', function() Snacks.picker.git_status() end, { desc = '[G]it [S]tatus' }},
  { 'n', '<leader>gl', function() Snacks.picker.git_log() end, { desc = '[G]it [L]og' }},
  { 'n', '<leader>gL', function() Snacks.picker.git_log_line() end, { desc = '[G]it [L]og (current line)' }},
  { 'n', '<leader>gd', function() Snacks.picker.git_diff() end, { desc = '[G]it [D]iff' }},

  -- grep
  { 'n', '<leader>sb', function() Snacks.picker.lines() end, { desc = '[S]earch [B]uffer lines' }},
  { 'n', '<leader>sB', function() Snacks.picker.grep_buffers() end, { desc = '[S]earch open [B]uffers' }},
  { 'n', '<leader>sw', function() Snacks.picker.grep_word() end, { desc = '[S]earch current [W]ord' }},
}

for _, map in ipairs(keymaps) do
    local mode, lhs, rhs, opts = map[1], map[2], map[3], map[4]
    vim.keymap.set(mode, lhs, rhs, opts)
end
