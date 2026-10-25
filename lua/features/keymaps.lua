-- Editor-wide keymaps.
-- Feature-specific keys live in their feature file (picker, git, lsp, format, ...).
--
-- VS Code-style where the terminal allows it. kitty reserves several
-- Ctrl+Shift+ combinations, so those use leader/F-key fallbacks. See CHEATSHEET.md.

local map = vim.keymap.set

-- Save: VS Code feel, works from normal, insert, visual.
map({ 'n', 'v' }, '<C-s>', '<cmd>silent! write<cr>', { desc = 'Save file' })
map('i', '<C-s>', '<C-o>:silent! write<CR>', { desc = 'Save file' })
map('n', '<leader>w', '<cmd>silent! write<cr>', { desc = 'Save file' })

-- Go to line (VS Code Ctrl+G).
map('n', '<C-g>', function()
  vim.ui.input({ prompt = 'Go to line: ' }, function(input)
    local line = tonumber(input)
    if not line then
      return
    end
    line = math.max(1, math.min(line, vim.api.nvim_buf_line_count(0)))
    vim.api.nvim_win_set_cursor(0, { line, 0 })
    vim.cmd('normal! zz')
  end)
end, { desc = 'Go to line' })

-- Toggle comments (VS Code Ctrl+/). Terminals often encode this as Ctrl-_.
for _, lhs in ipairs({ '<C-/>', '<C-_>' }) do
  map('n', lhs, 'gcc', { remap = true, desc = 'Toggle comment' })
  map('x', lhs, 'gc', { remap = true, desc = 'Toggle comment' })
end

-- Buffers. Ctrl+Tab is passed by kitty; ]b / [b always work.
map('n', '<C-Tab>', '<cmd>bnext<cr>', { desc = 'Next buffer' })
map('n', '<C-S-Tab>', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })
map('n', ']b', '<cmd>bnext<cr>', { desc = 'Next buffer' })
map('n', '[b', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })
map('n', '<M-w>', '<cmd>bdelete<cr>', { desc = 'Close buffer' })
map('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = 'Close buffer' })
map('n', '<leader>bb', '<cmd>b#<cr>', { desc = 'Alternate buffer' })

-- Windows. Alt+h/j/k/l is safe in the terminal; Ctrl+w remains Vim's prefix.
for key, direction in pairs({ h = 'h', j = 'j', k = 'k', l = 'l' }) do
  map('n', '<M-' .. key .. '>', '<C-w>' .. direction, { desc = 'Window ' .. direction })
end
map('n', '<leader>sv', '<C-w>v', { desc = 'Split right' })
map('n', '<leader>sh', '<C-w>s', { desc = 'Split below' })
map('n', '<leader>sx', '<cmd>close<cr>', { desc = 'Close window' })

-- Terminal: VS Code Ctrl+` (kitty does not reserve it). Fallback <leader>tt.
local function toggle_terminal()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].buftype == 'terminal' then
      if win == vim.api.nvim_get_current_win() then
        vim.cmd('hide')
      else
        vim.api.nvim_set_current_win(win)
      end
      return
    end
  end
  vim.cmd('botright split | terminal')
  vim.cmd('startinsert')
end

map({ 'n', 't' }, '<C-`>', toggle_terminal, { desc = 'Toggle terminal' })
map('n', '<leader>tt', toggle_terminal, { desc = 'Toggle terminal' })
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Leave terminal mode' })

-- Escape clears search highlighting (keeps the search pattern).
map('n', '<Esc>', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })

-- UI toggles.
map('n', '<leader>un', function()
  vim.wo.number = not vim.wo.number
  vim.wo.relativenumber = false
end, { desc = 'Toggle line numbers' })
map('n', '<leader>uw', function()
  vim.wo.wrap = not vim.wo.wrap
end, { desc = 'Toggle line wrap' })
map('n', '<leader>us', function()
  vim.wo.spell = not vim.wo.spell
  vim.notify('Spell ' .. (vim.wo.spell and 'on' or 'off'))
end, { desc = 'Toggle spell check' })

-- Diagnostics navigation works with LSP or any other diagnostic producer.
map('n', '<F8>', function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = 'Next diagnostic' })
map('n', '<S-F8>', function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = 'Previous diagnostic' })
