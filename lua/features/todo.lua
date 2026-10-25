-- TODO/FIXME highlighting and a project picker. No plugin.
vim.api.nvim_set_hl(0, 'TodoComment', { link = 'Todo' })

local pattern = [[\v<(TODO|FIXME|HACK|NOTE|XXX)>]]

local function highlight_current_window()
  if vim.w.todo_match then
    pcall(vim.fn.matchdelete, vim.w.todo_match)
    vim.w.todo_match = nil
  end
  if vim.b.large_file or vim.bo.filetype == 'qf' then
    return
  end
  vim.w.todo_match = vim.fn.matchadd('TodoComment', pattern)
end

vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, {
  callback = highlight_current_window,
})

local function pick_todos()
  local ok, fzf = pcall(require, 'fzf-lua')
  if not ok then
    vim.notify('fzf-lua is not available', vim.log.levels.ERROR)
    return
  end
  local ok_pick, err = pcall(fzf.grep, {
    search = [[\b(TODO|FIXME|HACK|NOTE|XXX)\b]],
    prompt = 'TODO> ',
  })
  if not ok_pick then
    vim.notify('TODO picker failed: ' .. tostring(err), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command('Todo', pick_todos, { desc = 'Search TODO/FIXME comments' })
vim.keymap.set('n', '<leader>st', pick_todos, { desc = 'Search TODOs' })
