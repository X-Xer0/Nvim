-- File explorer: mini.files (part of mini.nvim, no extra plugin).
-- Toggle with Ctrl+B (VS Code) or <leader>e.

-- mini.files expects netrw's FileExplorer augroup to exist. Creating the group
-- first avoids a harmless but noisy E216 during startup.
pcall(vim.api.nvim_create_augroup, 'FileExplorer', { clear = false })

require('mini.files').setup({
  windows = { preview = true },
})

local function toggle_explorer()
  local MiniFiles = require('mini.files')
  if vim.bo.filetype == 'minifiles' then
    MiniFiles.close()
    return
  end
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then
    path = vim.fn.getcwd()
  end
  MiniFiles.open(path, false)
end

vim.keymap.set('n', '<C-b>', toggle_explorer, { desc = 'Toggle file explorer' })
vim.keymap.set('n', '<C-S-e>', toggle_explorer, { desc = 'Toggle file explorer' })
vim.keymap.set('n', '<leader>e', toggle_explorer, { desc = 'Toggle file explorer' })

require('which-key').add({
  { '<leader>e', group = 'Explorer' },
})
