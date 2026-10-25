-- Project-wide search & replace with grug-far (ripgrep based).
-- Setup is deferred until the first use.

vim.pack.add({ { src = 'https://github.com/MagicDuck/grug-far.nvim' } })

local configured = false

local function ensure()
  if configured then
    return true
  end
  local ok, grug = pcall(require, 'grug-far')
  if not ok then
    return false
  end
  local ok_setup, err = pcall(grug.setup, {})
  configured = true
  if not ok_setup then
    vim.notify('grug-far setup failed: ' .. tostring(err), vim.log.levels.WARN)
  end
  return ok_setup
end

local function open_replace()
  if not ensure() then
    vim.notify('grug-far is not available', vim.log.levels.ERROR)
    return
  end
  local word = vim.fn.expand('<cword>')
  local opts = {}
  if word and word ~= '' then
    opts.prefills = { search = word }
  end
  local ok_open, err = pcall(require('grug-far').open, opts)
  if not ok_open then
    vim.notify('Could not open grug-far: ' .. tostring(err), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command('Replace', open_replace, { desc = 'Project-wide search and replace' })

-- Ctrl+Shift+H is reserved by kitty (scrollback), so the leader map is primary.
vim.keymap.set('n', '<leader>sr', open_replace, { desc = 'Project-wide replace' })
