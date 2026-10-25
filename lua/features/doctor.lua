-- :ConfigDoctor - a one-screen health report.

local config = require('config')

local M = {}

local function plugin_list()
  local ok, plugs = pcall(vim.pack.get)
  if not ok or type(plugs) ~= 'table' then
    return {}
  end
  local names = {}
  for _, plug in ipairs(plugs) do
    if type(plug) == 'table' then
      names[#names + 1] = plug.name or plug.spec and plug.spec.name or tostring(plug)
    else
      names[#names + 1] = tostring(plug)
    end
  end
  table.sort(names)
  return names
end

function M.report()
  local lines = {}
  local add = function(fmt, ...)
    lines[#lines + 1] = select('#', ...) > 0 and fmt:format(...) or fmt
  end

  add('ConfigDoctor')
  add('  Neovim         %s', tostring(vim.version()))
  add('  Config         %s', vim.fn.stdpath('config'))
  add('  Theme          %s', require('features.themes').current() or config.theme)
  add('  Completion     %s', vim.g.completion_engine or config.completion)
  add('  Format on save %s', config.format_on_save and 'on' or 'off')
  add('  Icons          %s', config.icons and 'Nerd Font' or 'off')

  if #vim.g.config_errors > 0 then
    add('  Errors         %d', #vim.g.config_errors)
    for _, err in ipairs(vim.g.config_errors) do
      add('    - %s', err)
    end
  else
    add('  Errors         none')
  end

  local plugins = plugin_list()
  add('  Plugins        %d', #plugins)
  add('    %s', table.concat(plugins, ', '))

  add('  LSP available  %s', table.concat(vim.g.lsp_servers_available or {}, ', '))
  if #(vim.g.lsp_servers_missing or {}) > 0 then
    local missing = {}
    for _, item in ipairs(vim.g.lsp_servers_missing) do
      missing[#missing + 1] = item.name .. ' (' .. item.exe .. ')'
    end
    add('  LSP missing    %s', table.concat(missing, ', '))
    add('    install: make packages')
  else
    add('  LSP missing    none')
  end

  local formatters = {
    'clang-format', 'stylua', 'ruff', 'prettier', 'shfmt', 'taplo',
  }
  local have, lack = {}, {}
  for _, fmt in ipairs(formatters) do
    if vim.fn.executable(fmt) == 1 then
      have[#have + 1] = fmt
    else
      lack[#lack + 1] = fmt
    end
  end
  add('  Formatters     %s', table.concat(have, ', '))
  if #lack > 0 then
    add('  Missing        %s', table.concat(lack, ', '))
  end

  local tools = { 'fzf', 'rg', 'fd', 'git', 'tree-sitter', 'node', 'python3', 'clangd' }
  local tool_status = {}
  for _, tool in ipairs(tools) do
    tool_status[#tool_status + 1] = tool .. (vim.fn.executable(tool) == 1 and ' ok' or ' MISSING')
  end
  add('  Tools          %s', table.concat(tool_status, ' | '))

  local parsers = {}
  for _, lang in ipairs(require('features.treesitter').languages) do
    local ok, result = pcall(vim.treesitter.language.add, lang)
    if ok and result == true then
      parsers[#parsers + 1] = lang
    end
  end
  add('  Parsers        %d/%d (%s)', #parsers, #require('features.treesitter').languages, table.concat(parsers, ', '))

  add('  Run :checkhealth for provider/LSP/treesitter details.')
  return lines
end

vim.api.nvim_create_user_command('ConfigDoctor', function()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, M.report())
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].filetype = 'markdown'
  vim.bo[buf].modifiable = false
  vim.cmd('botright 18split')
  vim.api.nvim_win_set_buf(0, buf)
  vim.wo.wrap = true
  vim.wo.number = false
  vim.wo.signcolumn = 'no'
  for _, lhs in ipairs({ 'q', '<Esc>' }) do
    vim.keymap.set('n', lhs, '<cmd>close<cr>', { buffer = buf, desc = 'Close ConfigDoctor' })
  end
end, { desc = 'Show config health report' })

return M
