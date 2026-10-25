-- In-buffer Markdown rendering (no browser, no Node dependency).
-- LaTeX math is disabled because it pulls optional parsers/utilities we do not
-- need; this also keeps :checkhealth clean. Toggle with <leader>um.

vim.pack.add({ { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim' } })

local ok, render = pcall(require, 'render-markdown')
if ok then
  local ok_setup, err = pcall(render.setup, { latex = { enabled = false } })
  if not ok_setup then
    vim.notify('render-markdown setup failed: ' .. tostring(err), vim.log.levels.WARN)
  end
end

vim.keymap.set('n', '<leader>um', function()
  local ok_cmd, err = pcall(vim.cmd, 'RenderMarkdown toggle')
  if not ok_cmd then
    vim.notify('Markdown rendering is unavailable: ' .. tostring(err), vim.log.levels.WARN)
  end
end, { desc = 'Toggle Markdown rendering' })
