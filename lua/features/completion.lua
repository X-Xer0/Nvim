-- Completion.
-- config.completion = 'blink'  -> blink.cmp v1 (pinned), best IDE feel
-- config.completion = 'builtin' -> native vim.lsp.completion, zero extra plugins
-- If blink fails to set up, this feature falls back to builtin automatically.

local config = require('config')

local function setup_builtin()
  config.completion = 'builtin'
  vim.g.completion_engine = 'builtin'
  vim.opt.completeopt = 'menuone,noselect,popup'
end

if config.completion == 'blink' then
  vim.pack.add({
    { src = 'https://github.com/Saghen/blink.cmp', name = 'blink.cmp', version = 'v1.10.2' },
  })

  local ok, blink = pcall(require, 'blink.cmp')
  if not ok then
    vim.notify('blink.cmp is unavailable; using built-in completion.', vim.log.levels.WARN)
    setup_builtin()
  else
    local ok_setup, err = pcall(blink.setup, {
      keymap = {
        ['<Tab>'] = { 'select_and_accept', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'fallback' },
        ['<C-space>'] = { 'show', 'fallback' },
        ['<C-e>'] = { 'hide', 'fallback' },
        ['<C-n>'] = { 'select_next', 'fallback' },
        ['<C-p>'] = { 'select_prev', 'fallback' },
      },
      appearance = { nerd_font_variant = 'mono' },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
      },
      sources = { default = { 'lsp', 'path', 'buffer' } },
      signature = { enabled = true },
      fuzzy = { implementation = 'prefer_rust_with_warning' },
    })
    if not ok_setup then
      vim.notify('blink.cmp setup failed: ' .. tostring(err) .. '\nUsing built-in completion.', vim.log.levels.WARN)
      setup_builtin()
    else
      vim.g.completion_engine = 'blink'
      vim.opt.completeopt = 'menuone,noselect,popup'
      -- blink's configured keymap did not register <C-space> reliably on 0.12;
      -- this explicit map keeps the VS Code-style trigger working.
      vim.keymap.set('i', '<C-Space>', function()
        require('blink.cmp').show()
      end, { desc = 'Show completion' })
    end
  end
else
  setup_builtin()
end
