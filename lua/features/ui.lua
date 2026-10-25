-- Icons, which-key, and a small statusline. No lualine/bufferline/noice.

local config = require('config')

vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.nvim' },
  { src = 'https://github.com/folke/which-key.nvim' },
})

-- mini.icons is the single icon provider. Other plugins that expect
-- nvim-web-devicons (grug-far, render-markdown, ...) use the compatibility mock.
local MiniIcons = require('mini.icons')
MiniIcons.setup({ style = config.icons and 'glyph' or 'ascii' })
MiniIcons.mock_nvim_web_devicons()

require('which-key').setup({
  delay = 300,
  icons = { mappings = config.icons },
  win = { border = 'rounded' },
})

require('which-key').add({
  { '<leader>a', group = 'Aesthetic' },
  { '<leader>b', group = 'Buffer' },
  { '<leader>c', group = 'Code' },
  { '<leader>f', group = 'Find' },
  { '<leader>g', group = 'Git' },
  { '<leader>q', group = 'Sessions' },
  { '<leader>s', group = 'Search / Symbols' },
  { '<leader>t', group = 'Terminal' },
  { '<leader>u', group = 'UI / Toggles' },
  { '<leader>x', group = 'Diagnostics' },
})

-- Statusline ---------------------------------------------------------------
local function mode_text()
  local mode = vim.api.nvim_get_mode().mode
  local labels = {
    n = 'NORMAL', i = 'INSERT', v = 'VISUAL', V = 'V-LINE', ['\22'] = 'V-BLOCK',
    R = 'REPLACE', c = 'COMMAND', t = 'TERMINAL', s = 'SELECT', S = 'S-LINE',
    ['!'] = 'SHELL', r = 'PROMPT', ['\19'] = 'SELECT',
  }
  return labels[mode] or mode:upper()
end

local function file_text()
  local name = vim.fn.expand('%:t')
  if name == '' then
    name = '[No Name]'
  end
  local icon = ''
  if config.icons and name ~= '[No Name]' then
    local ok, value = pcall(MiniIcons.get, 'file', name)
    if ok and type(value) == 'string' then
      icon = value .. ' '
    end
  end
  local flags = ''
  if vim.bo.modified then
    flags = flags .. ' ●'
  end
  if not vim.bo.modifiable then
    flags = flags .. ' '
  end
  return icon .. name .. flags
end

local function git_text()
  local d = vim.b.gitsigns_status_dict
  if type(d) ~= 'table' then
    return ''
  end
  local parts = {}
  if d.head and d.head ~= '' then
    parts[#parts + 1] = d.head
  end
  if (d.added or 0) > 0 then
    parts[#parts + 1] = '+' .. d.added
  end
  if (d.changed or 0) > 0 then
    parts[#parts + 1] = '~' .. d.changed
  end
  if (d.removed or 0) > 0 then
    parts[#parts + 1] = '-' .. d.removed
  end
  return table.concat(parts, ' ')
end

local function diag_text()
  local ok, counts = pcall(vim.diagnostic.count, 0)
  if not ok or type(counts) ~= 'table' then
    return ''
  end
  local icons = { [1] = 'E', [2] = 'W', [3] = 'I', [4] = 'H' }
  if config.icons then
    icons = { [1] = 'E', [2] = 'W', [3] = 'I', [4] = 'H' }
  end
  local parts = {}
  for severity = 1, 4 do
    local n = counts[severity] or 0
    if n > 0 then
      parts[#parts + 1] = icons[severity] .. n
    end
  end
  return table.concat(parts, ' ')
end

local function lsp_text()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then
    return ''
  end
  local names = {}
  for _, client in ipairs(clients) do
    names[#names + 1] = client.name
  end
  local text = table.concat(names, ',')
  if #text > 24 then
    text = text:sub(1, 23) .. '…'
  end
  return '[' .. text .. ']'
end

vim.api.nvim_set_hl(0, 'ConfigStatusMode', { link = 'ModeMsg', bold = true })
vim.api.nvim_set_hl(0, 'ConfigStatusFile', { link = 'Normal' })
vim.api.nvim_set_hl(0, 'ConfigStatusGit', { link = 'Added' })
vim.api.nvim_set_hl(0, 'ConfigStatusDiag', { link = 'DiagnosticWarn' })
vim.api.nvim_set_hl(0, 'ConfigStatusLsp', { link = 'DiagnosticInfo' })
vim.api.nvim_set_hl(0, 'ConfigStatusPos', { link = 'LineNr' })

_G.ConfigStatusline = function()
  local git = git_text()
  local diag = diag_text()
  return table.concat({
    '%#ConfigStatusMode# ' .. mode_text() .. ' ',
    '%#ConfigStatusFile#%<%{v:lua.ConfigStatuslineFile()}',
    git ~= '' and ' %#ConfigStatusGit#' .. git or '',
    '%=',
    diag ~= '' and '%#ConfigStatusDiag# ' .. diag or '',
    lsp_text() ~= '' and ' %#ConfigStatusLsp#' .. lsp_text() or '',
    '%#ConfigStatusPos# %l:%c ',
  })
end

_G.ConfigStatuslineFile = function()
  return ' ' .. file_text()
end

vim.o.statusline = '%!v:lua.ConfigStatusline()'

-- Keep the statusline fresh when diagnostics/LSP/git signs change.
vim.api.nvim_create_autocmd({ 'DiagnosticChanged', 'LspProgress' }, {
  callback = function()
    pcall(vim.cmd, 'redrawstatus')
  end,
})
