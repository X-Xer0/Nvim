-- In-buffer Markdown rendering (no browser, no Node dependency).
-- The plugin is loaded at startup but its setup is deferred until the first
-- Markdown buffer, so plain startup stays fast. Toggle with <leader>um.

vim.pack.add({ { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim' } })

local configured = false

local function ensure()
  if configured then
    return true
  end
  local ok, render = pcall(require, 'render-markdown')
  if not ok then
    return false
  end
  local ok_setup, err = pcall(render.setup, {})
  configured = true
  if not ok_setup then
    vim.notify('render-markdown setup failed: ' .. tostring(err), vim.log.levels.WARN)
  end
  return ok_setup
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = ensure,
})

vim.keymap.set('n', '<leader>um', function()
  if not ensure() then
    return
  end
  local ok_cmd, err = pcall(vim.cmd, 'RenderMarkdown toggle')
  if not ok_cmd then
    vim.notify('Markdown rendering is unavailable: ' .. tostring(err), vim.log.levels.WARN)
  end
end, { desc = 'Toggle Markdown rendering' })
