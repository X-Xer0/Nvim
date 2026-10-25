-- Fuzzy finding with fzf-lua. fzf, rg, and fd are already installed.
-- fzf-lua is set up lazily so it does not cost startup time.

local config = require('config')

vim.pack.add({ { src = 'https://github.com/ibhagwan/fzf-lua' } })

local fzf

local function get_fzf()
  if fzf then
    return fzf
  end
  local ok, mod = pcall(require, 'fzf-lua')
  if not ok then
    vim.notify('fzf-lua failed to load; finder shortcuts disabled.', vim.log.levels.ERROR)
    return nil
  end
  local ok_setup, err = pcall(mod.setup, {
    'default',
    winopts = {
      height = 0.85,
      width = 0.80,
      preview = { layout = 'flex' },
    },
    fzf_colors = true,
  })
  if not ok_setup then
    vim.notify('fzf-lua setup failed: ' .. tostring(err), vim.log.levels.ERROR)
    return nil
  end
  if type(mod.register_ui_select) == 'function' then
    pcall(mod.register_ui_select)
  end
  fzf = mod
  return fzf
end

local function picker(fn)
  return function()
    local mod = get_fzf()
    if not mod then
      return
    end
    local ok, err = pcall(fn, mod)
    if not ok then
      vim.notify('Picker failed: ' .. tostring(err), vim.log.levels.ERROR)
    end
  end
end

local function find_in_file(mod)
  if type(mod.lgrep_curbuf) == 'function' then
    mod.lgrep_curbuf()
  else
    mod.blines()
  end
end

-- VS Code-style keys that the terminal passes through.
vim.keymap.set('n', '<C-p>', picker(function(mod) mod.files() end), { desc = 'Quick open files' })
vim.keymap.set('n', '<C-f>', picker(find_in_file), { desc = 'Find in current file' })
vim.keymap.set('n', '<F1>', picker(function(mod) mod.commands() end), { desc = 'Command palette' })
vim.keymap.set('n', '<C-S-g>', picker(function(mod) mod.git_status() end), { desc = 'Git status picker' })
vim.keymap.set('n', '<C-S-m>', picker(function(mod) mod.diagnostics_document() end), { desc = 'Document diagnostics' })

-- Leader fallbacks (also primary keys for kitty-reserved combinations).
vim.keymap.set('n', '<leader>ff', picker(function(mod) mod.files() end), { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', picker(function(mod) mod.live_grep() end), { desc = 'Live grep project' })
vim.keymap.set('n', '<leader>fb', picker(function(mod) mod.buffers() end), { desc = 'Buffers' })
vim.keymap.set('n', '<leader>fr', picker(function(mod) mod.oldfiles() end), { desc = 'Recent files' })
vim.keymap.set('n', '<leader>fh', picker(function(mod) mod.help_tags() end), { desc = 'Help tags' })
vim.keymap.set('n', '<leader>fk', picker(function(mod) mod.keymaps() end), { desc = 'Keymaps' })
vim.keymap.set('n', '<leader>fc', picker(function(mod) mod.commands() end), { desc = 'Commands' })
vim.keymap.set('n', '<leader>ss', picker(function(mod) mod.lsp_document_symbols() end), { desc = 'Document symbols' })
vim.keymap.set('n', '<leader>sS', picker(function(mod) mod.lsp_workspace_symbols() end), { desc = 'Workspace symbols' })
vim.keymap.set('n', '<leader>xx', picker(function(mod) mod.diagnostics_workspace() end), { desc = 'Workspace diagnostics' })
vim.keymap.set('n', '<leader>xd', picker(function(mod) mod.diagnostics_document() end), { desc = 'Document diagnostics' })

-- Warm fzf after the editor is already usable. `VeryLazy` is a lazy.nvim
-- event, not a Neovim event; VimEnter + schedule defers this past startup.
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function()
    vim.schedule(get_fzf)
  end,
})

vim.g.finder = {
  fzf = vim.fn.executable('fzf') == 1,
  rg = vim.fn.executable('rg') == 1,
  fd = vim.fn.executable('fd') == 1,
  icons = config.icons,
}
