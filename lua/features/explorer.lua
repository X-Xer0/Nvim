-- File explorer: mini.files (part of mini.nvim, no extra plugin).
-- Ctrl+B is the reliable shortcut; kitty itself reserves Ctrl+Shift+E for
-- "open URL with hints", so that key never reaches Neovim.
--
-- mini.files defaults use l/h, not Enter. We add Enter/Tab as open actions so
-- the explorer behaves like a normal file picker. Enter on a file closes the
-- explorer and opens the file in the window that was active before it.

pcall(vim.api.nvim_create_augroup, 'FileExplorer', { clear = false })

local MiniFiles = require('mini.files')

MiniFiles.setup({
  windows = {
    preview = true,
    width_preview = 60,
  },
  mappings = {
    go_in = 'l',
    go_in_plus = '<CR>', -- open file and close explorer
    go_out = 'h',
    go_out_plus = 'H',
  },
})

-- Tab/Shift+Tab are aliases for the same actions.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'minifiles',
  callback = function(ev)
    vim.keymap.set('n', '<Tab>', function()
      MiniFiles.go_in({ close_on_file = true })
    end, { buffer = ev.buf, desc = 'Open file/enter directory' })
    vim.keymap.set('n', '<S-Tab>', function()
      MiniFiles.go_out()
    end, { buffer = ev.buf, desc = 'Go to parent directory' })
  end,
})

local function toggle_explorer()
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
vim.keymap.set('n', '<leader>e', toggle_explorer, { desc = 'Toggle file explorer' })

require('which-key').add({
  { '<leader>e', group = 'Explorer' },
})
