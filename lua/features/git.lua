-- Git hunks and blame via gitsigns. No lazygit/dashboard.
-- Git status picker is on <C-S-g> (VS Code Source Control) in features/picker.lua.

vim.pack.add({ { src = 'https://github.com/lewis6991/gitsigns.nvim' } })

require('gitsigns').setup({
  signs = {
    add = { text = '▎' },
    change = { text = '▎' },
    delete = { text = '▎' },
    topdelete = { text = '▎' },
    changedelete = { text = '▎' },
    untracked = { text = '▎' },
  },
  signcolumn = true,
  sign_priority = 6,
  update_debounce = 150,
  attach_to_untracked = true,
  current_line_blame = false,
  current_line_blame_opts = { delay = 500, virt_text_pos = 'eol' },
  on_attach = function(bufnr)
    local gs = require('gitsigns')
    local map = function(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = bufnr, desc = desc })
    end

    map(']h', function()
      gs.nav_hunk('next')
    end, 'Next git hunk')
    map('[h', function()
      gs.nav_hunk('prev')
    end, 'Previous git hunk')
    map('<leader>ghs', gs.stage_hunk, 'Stage hunk')
    map('<leader>ghr', gs.reset_hunk, 'Reset hunk')
    map('<leader>ghp', gs.preview_hunk, 'Preview hunk')
    map('<leader>ghu', gs.undo_stage_hunk, 'Undo stage hunk')
    map('<leader>ghb', function()
      gs.blame_line({ full = true })
    end, 'Blame line')
    map('<leader>ghd', gs.diffthis, 'Diff this file')
    map('<leader>gS', gs.stage_buffer, 'Stage buffer')
    map('<leader>gR', gs.reset_buffer, 'Reset buffer')
  end,
})

local function git_status()
  local ok, err = pcall(function()
    require('fzf-lua').git_status()
  end)
  if not ok then
    vim.notify('Git status picker failed: ' .. tostring(err), vim.log.levels.ERROR)
  end
end

vim.keymap.set('n', '<leader>gg', git_status, { desc = 'Git status picker' })

require('which-key').add({
  { '<leader>gh', group = 'Git hunks' },
})
