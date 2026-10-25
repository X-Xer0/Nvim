-- Native LSP: no nvim-lspconfig, no Mason.
-- Server definitions live in lsp/*.lua and are loaded by Neovim itself.

local config = require('config')

local servers = {
  clangd = { exe = 'clangd' },
  lua_ls = { exe = 'lua-language-server' },
  pyright = { exe = 'pyright-langserver' },
  ruff = { exe = 'ruff' },
  ts_ls = { exe = 'typescript-language-server' },
  html = { exe = 'vscode-html-language-server' },
  cssls = { exe = 'vscode-css-language-server' },
  jsonls = { exe = 'vscode-json-language-server' },
  marksman = { exe = 'marksman' },
  yamlls = { exe = 'yaml-language-server' },
  bashls = { exe = 'bash-language-server' },
  taplo = { exe = 'taplo' },
}

-- Diagnostics ---------------------------------------------------------------
local severity = vim.diagnostic.severity
local icons = config.icons
  and { [1] = '󰅚', [2] = '󰀪', [3] = '󰋽', [4] = '󰌶' }
  or { [1] = 'E', [2] = 'W', [3] = 'I', [4] = 'H' }

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  underline = true,
  virtual_text = {
    spacing = 2,
    source = 'if_many',
    severity = { min = severity.WARN },
  },
  signs = {
    text = icons,
    numhl = false,
    linehl = false,
  },
  float = {
    border = 'rounded',
    source = true,
    focusable = false,
  },
})

-- Capabilities: blink adds its completion/signature capabilities when in use.
local capabilities = vim.lsp.protocol.make_client_capabilities()
if config.completion == 'blink' then
  local ok, blink = pcall(require, 'blink.cmp')
  if ok and type(blink.get_lsp_capabilities) == 'function' then
    local ok_caps, merged = pcall(blink.get_lsp_capabilities, capabilities)
    if ok_caps and type(merged) == 'table' then
      capabilities = merged
    end
  end
end
vim.lsp.config('*', { capabilities = capabilities })

-- Turn off semantic tokens: treesitter is the highlighter here, and this saves
-- CPU on larger files. Toggle not exposed; edit this line if you want them.
pcall(vim.lsp.semantic_tokens.enable, false)
pcall(vim.lsp.log.set_level, 'warn')

-- Only enable servers whose executable exists. Missing ones are reported by
-- :ConfigDoctor and do not produce errors during editing.
local enabled, missing = {}, {}
for name, spec in pairs(servers) do
  if vim.fn.executable(spec.exe) == 1 then
    enabled[#enabled + 1] = name
  else
    missing[#missing + 1] = { name = name, exe = spec.exe }
  end
end
table.sort(enabled)
table.sort(missing, function(a, b)
  return a.name < b.name
end)
vim.g.lsp_servers_available = enabled
vim.g.lsp_servers_missing = missing
vim.lsp.enable(enabled)

-- LSP keymaps and per-buffer setup -----------------------------------------
local function on_attach(client, bufnr)
  local map = function(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { buffer = bufnr, desc = desc })
  end

  map('F2', vim.lsp.buf.rename, 'Rename symbol')
  map('F12', vim.lsp.buf.definition, 'Go to definition')
  map('<S-F12>', vim.lsp.buf.references, 'Find references')
  map('<C-.>', vim.lsp.buf.code_action, 'Code action')
  map('<leader>ca', vim.lsp.buf.code_action, 'Code action')
  map('<leader>cr', vim.lsp.buf.rename, 'Rename symbol')
  map('<leader>co', function()
    vim.lsp.buf.code_action({
      apply = true,
      context = { only = { 'source.organizeImports' }, diagnostics = {} },
    })
  end, 'Organize imports')
  map('[d', function()
    vim.diagnostic.jump({ count = -1, float = true })
  end, 'Previous diagnostic')
  map(']d', function()
    vim.diagnostic.jump({ count = 1, float = true })
  end, 'Next diagnostic')

  -- Native completion fallback when blink is disabled/failed.
  if config.completion ~= 'blink' then
    if vim.bo[bufnr].omnifunc == '' then
      vim.bo[bufnr].omnifunc = 'v:lua.vim.lsp.omnifunc'
    end
    vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
    vim.keymap.set('i', '<C-space>', function()
      vim.lsp.completion.get()
    end, { buffer = bufnr, desc = 'LSP completion' })
  end

  -- Inlay hints are useful but can be noisy; start off, toggle with <leader>uh.
  pcall(vim.lsp.inlay_hint.enable, false, { bufnr = bufnr })
end

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end
    -- Large files: detach the buffer and stop the server instead of letting it
    -- index/analyse them.
    if vim.b[ev.buf].large_file then
      pcall(vim.lsp.buf_detach_client, ev.buf, client.id)
      pcall(client.detach, client, ev.buf)
      client:stop()
      return
    end
    on_attach(client, ev.buf)
  end,
})

vim.keymap.set('n', '<leader>uh', function()
  local on = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(not on, { bufnr = 0 })
  vim.notify('Inlay hints ' .. (not on and 'on' or 'off'))
end, { desc = 'Toggle inlay hints' })
