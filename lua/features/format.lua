-- Formatting with conform.nvim. Format-on-save is on for code, off for Markdown
-- (Prettier would reflow prose). Toggle with <leader>uf.

local config = require('config')

vim.pack.add({ { src = 'https://github.com/stevearc/conform.nvim' } })

require('conform').setup({
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'ruff_format' },
    c = { 'clang-format' },
    cpp = { 'clang-format' },
    javascript = { 'prettier' },
    javascriptreact = { 'prettier' },
    typescript = { 'prettier' },
    typescriptreact = { 'prettier' },
    html = { 'prettier' },
    css = { 'prettier' },
    scss = { 'prettier' },
    less = { 'prettier' },
    json = { 'prettier' },
    jsonc = { 'prettier' },
    yaml = { 'prettier' },
    markdown = { 'prettier' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
    zsh = { 'shfmt' },
    toml = { 'taplo' },
  },
  formatters = {
    taplo = {
      command = 'taplo',
      args = { 'fmt', '-' },
      stdin = true,
    },
  },
  format_on_save = function(bufnr)
    if not config.format_on_save then
      return nil
    end
    if vim.b[bufnr].large_file then
      return nil
    end
    if vim.bo[bufnr].buftype ~= '' then
      return nil
    end
    if config.format_on_save_skip[vim.bo[bufnr].filetype] then
      return nil
    end
    return { timeout_ms = 1000, lsp_format = 'fallback' }
  end,
})

local function format()
  local ok, err = pcall(require('conform').format, {
    async = false,
    lsp_format = 'fallback',
    timeout_ms = 2000,
  })
  if not ok then
    vim.notify('Format failed: ' .. tostring(err), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command('Format', format, { desc = 'Format current buffer' })

vim.keymap.set({ 'n', 'v' }, '<C-S-i>', format, { desc = 'Format buffer' })
vim.keymap.set({ 'n', 'v' }, '<M-S-f>', format, { desc = 'Format buffer' })
vim.keymap.set({ 'n', 'v' }, '<leader>cf', format, { desc = 'Format buffer' })

vim.keymap.set('n', '<leader>uf', function()
  config.format_on_save = not config.format_on_save
  vim.notify('Format on save ' .. (config.format_on_save and 'on' or 'off'))
end, { desc = 'Toggle format on save' })
