-- Manual sessions with mini.sessions. Nothing is restored automatically;
-- you decide when to save/load.

local MiniSessions = require('mini.sessions')

MiniSessions.setup({
  autoread = false,
  autowrite = false,
  directory = vim.fs.joinpath(vim.fn.stdpath('state'), 'sessions'),
  file = 'Session.vim',
})

local function session_name()
  local name = vim.fn.fnamemodify(vim.fn.getcwd(), ':t')
  if name == '' or name == '.' then
    name = 'default'
  end
  return name
end

vim.keymap.set('n', '<leader>qs', function()
  local ok, err = pcall(MiniSessions.write, session_name())
  if not ok then
    vim.notify('Could not save session: ' .. tostring(err), vim.log.levels.ERROR)
  end
end, { desc = 'Save session' })

vim.keymap.set('n', '<leader>ql', function()
  MiniSessions.select()
end, { desc = 'Load session' })

vim.keymap.set('n', '<leader>qd', function()
  MiniSessions.select('delete')
end, { desc = 'Delete session' })

require('which-key').add({
  { '<leader>q', group = 'Sessions' },
})
