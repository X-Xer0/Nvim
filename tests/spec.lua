-- Headless acceptance tests for the whole config.
-- Run: make test
-- Exits non-zero on failure.

local T = { pass = 0, fail = 0, skip = 0 }

local function check(name, ok, detail)
  if ok then
    T.pass = T.pass + 1
    print('PASS  ' .. name)
  else
    T.fail = T.fail + 1
    print('FAIL  ' .. name .. (detail and ('  -- ' .. tostring(detail)) or ''))
  end
end

local function skip(name, why)
  T.skip = T.skip + 1
  print('SKIP  ' .. name .. (why and ('  -- ' .. why) or ''))
end

local function map_exists(lhs, mode)
  local m = vim.fn.maparg(lhs, mode or 'n', false, true)
  return type(m) == 'table' and m.lhs ~= nil
end

local function buffer_map_exists(buf, lhs)
  local plain = lhs:gsub('[<>]', '')
  for _, m in ipairs(vim.api.nvim_buf_get_keymap(buf, 'n')) do
    if m.lhs == lhs or m.lhs == plain then
      return true
    end
  end
  return false
end

local root = vim.fn.stdpath('config')
local fixture = function(name)
  return vim.fs.joinpath(root, 'tests', 'fixtures', name)
end

local function open(path)
  vim.cmd('edit! ' .. vim.fn.fnameescape(path))
end

local function clients(name)
  if not name then
    return vim.lsp.get_clients({ bufnr = 0 })
  end
  local out = {}
  for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    if c.name == name then
      out[#out + 1] = c
    end
  end
  return out
end

local function wait_client(name, timeout)
  return vim.wait(timeout or 30000, function()
    return #clients(name) > 0
  end, 200)
end

local function close_buffer()
  pcall(vim.cmd, 'bdelete!')
end

-- 0. Config loaded cleanly -------------------------------------------------
check('config loads with no feature errors', #vim.g.config_errors == 0, table.concat(vim.g.config_errors, '; '))
check('Neovim >= 0.12', vim.fn.has('nvim-0.12') == 1)
check('leader is space', vim.g.mapleader == ' ')
check('completion engine selected', vim.g.completion_engine == 'blink' or vim.g.completion_engine == 'builtin', vim.g.completion_engine)

-- 1. Options --------------------------------------------------------------
check('absolute line numbers', vim.o.number == true)
check('relativenumber off (VS Code-like)', vim.o.relativenumber == false)
check('clipboard uses unnamedplus', vim.o.clipboard:find('unnamedplus', 1, true) ~= nil)
check('termguicolors', vim.o.termguicolors == true)
check('undo persisted', vim.o.undofile == true)
check('hidden buffers', vim.o.hidden == true)
check('completeopt has noselect', vim.o.completeopt:find('noselect', 1, true) ~= nil)
check('global statusline', vim.o.laststatus == 3)
check('swap directory exists', vim.fn.isdirectory(vim.fn.stdpath('state') .. '/swap') == 1)
check('undo directory exists', vim.fn.isdirectory(vim.fn.stdpath('state') .. '/undo') == 1)

-- 2. Plugins --------------------------------------------------------------
local expected_plugins = {
  'blink.cmp', 'catppuccin', 'conform.nvim', 'flash.nvim', 'fzf-lua',
  'gitsigns.nvim', 'grug-far.nvim', 'gruvbox.nvim', 'kanagawa', 'mini.nvim',
  'nvim-treesitter', 'render-markdown.nvim', 'rose-pine', 'tokyonight.nvim',
  'which-key.nvim',
}
local loaded_plugins = {}
for _, plug in ipairs(vim.pack.get()) do
  local name = (plug.spec and plug.spec.name) or plug.name
  if name then
    loaded_plugins[name] = plug.rev or true
  end
end
for _, name in ipairs(expected_plugins) do
  check('plugin: ' .. name, loaded_plugins[name] ~= nil)
end
check('plugin count is 16', #vim.pack.get() == 16, #vim.pack.get())

-- 3. Keymaps and commands -------------------------------------------------
for _, key in ipairs({ '<C-p>', '<C-f>', '<C-b>', '<C-S-m>', '<C-S-g>', '<C-S-i>', '<F1>', '<C-s>', '<leader>sr', '<leader>qs', '<leader>st', '<leader>ua', '<leader>ut', '<leader>gg', '<leader>uh', '<leader>bd', '<leader>ff', '<leader>fg', '<leader>ss', '<leader>xx' }) do
  check('keymap ' .. key, map_exists(key, 'n'))
end
check('insert Ctrl+Space completion', map_exists('<C-Space>', 'i'))
check('flash on s', map_exists('s', 'n'))
check('mini.surround on gsa', map_exists('gsa', 'n'))
check('comment toggle', map_exists('<C-_>', 'n') or map_exists('<C-/>', 'n'))

for _, cmd in ipairs({ 'Theme', 'ThemeInstallAll', 'Font', 'Aesthetic', 'ConfigDoctor', 'Replace', 'Todo', 'Format', 'TSInstallAll', 'Preview', 'Dashboard' }) do
  check('command :' .. cmd, vim.fn.exists(':' .. cmd) == 2)
end

-- 4. Themes ---------------------------------------------------------------
local themes = require('features.themes')
check('five themes registered', #themes.names == 5)
for _, name in ipairs(themes.names) do
  check('theme applies: ' .. name, themes.apply(name, { no_save = true, quiet = true }))
end
check('catppuccin is active for tests', themes.apply('catppuccin', { no_save = true, quiet = true }))

-- 5. Treesitter -----------------------------------------------------------
open(fixture('hello.cpp'))
local cpp_buf = vim.api.nvim_get_current_buf()
local ts_ok = vim.wait(5000, function()
  return vim.treesitter.highlighter.active[cpp_buf] ~= nil
end, 100)
check('treesitter highlights C++', ts_ok)
close_buffer()

-- 6. LSP: C++ (clangd always installed) ------------------------------------
open(fixture('hello.cpp'))
local cpp_buf2 = vim.api.nvim_get_current_buf()
check('clangd attaches', wait_client('clangd', 30000))
vim.wait(3000, function()
  return buffer_map_exists(cpp_buf2, '<F2>')
end, 50)
check('C++ buffer-local F2 rename', buffer_map_exists(cpp_buf2, '<F2>'))
check('C++ buffer-local F12 definition', buffer_map_exists(cpp_buf2, '<F12>'))
local diag_ok = vim.wait(20000, function()
  return #vim.diagnostic.get(cpp_buf2) > 0
end, 200)
check('clangd publishes diagnostics', diag_ok, (#vim.diagnostic.get(cpp_buf2)) .. ' diagnostics')
check('blink or native completion is enabled', vim.bo[cpp_buf2].omnifunc ~= '' or vim.g.completion_engine == 'blink')
close_buffer()

-- 7. Formatting (clang-format always installed with clang) -----------------
if vim.fn.executable('clang-format') == 1 then
  local tmp = vim.fn.tempname() .. '.cpp'
  vim.fn.writefile({ 'int main(){int x=1;return x;}' }, tmp)
  open(tmp)
  local before = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
  local ok_format = pcall(require('conform').format, {
    bufnr = 0,
    formatters = { 'clang-format' },
    timeout_ms = 5000,
    lsp_format = 'never',
  })
  local after = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
  check('conform runs clang-format', ok_format and after ~= before, after)
  close_buffer()
  pcall(os.remove, tmp)
else
  skip('formatting', 'clang-format missing')
end

-- 8. Other language servers (skip if package not installed) ----------------
local server_files = {
  { file = 'hello.py', servers = { 'pyright', 'ruff' }, exes = { 'pyright-langserver', 'ruff' } },
  { file = 'hello.ts', servers = { 'ts_ls' }, exes = { 'typescript-language-server' } },
  { file = 'hello.lua', servers = { 'lua_ls' }, exes = { 'lua-language-server' } },
  { file = 'hello.html', servers = { 'html' }, exes = { 'vscode-html-language-server' } },
  { file = 'hello.css', servers = { 'cssls' }, exes = { 'vscode-css-language-server' } },
  { file = 'hello.json', servers = { 'jsonls' }, exes = { 'vscode-json-language-server' } },
  { file = 'hello.md', servers = { 'marksman' }, exes = { 'marksman' } },
  { file = 'hello.yaml', servers = { 'yamlls' }, exes = { 'yaml-language-server' } },
  { file = 'hello.toml', servers = { 'taplo' }, exes = { 'taplo' } },
  { file = 'hello.sh', servers = { 'bashls' }, exes = { 'bash-language-server' } },
}

for _, case in ipairs(server_files) do
  local missing = {}
  for _, exe in ipairs(case.exes) do
    if vim.fn.executable(exe) ~= 1 then
      missing[#missing + 1] = exe
    end
  end
  if #missing > 0 then
    skip('LSP ' .. case.file, 'missing: ' .. table.concat(missing, ', '))
  else
    open(fixture(case.file))
    for _, server in ipairs(case.servers) do
      check(('LSP %s: %s'):format(case.file, server), wait_client(server, 30000))
    end
    close_buffer()
  end
end

-- 9. Formatter matrix (skips missing tools) -------------------------------
local format_cases = {
  { label = 'stylua', exe = 'stylua', ext = '.lua', fmt = 'stylua', lines = { 'local function f( ) return 1 end' } },
  { label = 'ruff_format', exe = 'ruff', ext = '.py', fmt = 'ruff_format', lines = { 'def f( ):', ' return 1' } },
  { label = 'prettier (ts)', exe = 'prettier', ext = '.ts', fmt = 'prettier', lines = { 'const x={a:1,b:2}' } },
  { label = 'prettier (html)', exe = 'prettier', ext = '.html', fmt = 'prettier', lines = { '<div>', '<span>x</span>', '</div>' } },
  { label = 'prettier (json)', exe = 'prettier', ext = '.json', fmt = 'prettier', lines = { '{"a":1,"b":[1,2]}' } },
  { label = 'prettier (yaml)', exe = 'prettier', ext = '.yaml', fmt = 'prettier', lines = { 'a:   1', 'b:  [1,2]' } },
  { label = 'shfmt', exe = 'shfmt', ext = '.sh', fmt = 'shfmt', lines = { 'if [ -z "$x" ];then echo hi;fi' } },
  { label = 'taplo', exe = 'taplo', ext = '.toml', fmt = 'taplo', lines = { 'title="x"', '[section]', 'a=1', 'b = [1,2,3]' } },
}

for _, case in ipairs(format_cases) do
  if vim.fn.executable(case.exe) ~= 1 then
    skip('formatter ' .. case.label, 'missing: ' .. case.exe)
  else
    local tmp = vim.fn.tempname() .. case.ext
    vim.fn.writefile(case.lines, tmp)
    open(tmp)
    local before = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
    local ok_format, err = pcall(require('conform').format, {
      bufnr = 0,
      formatters = { case.fmt },
      timeout_ms = 5000,
      lsp_format = 'never',
    })
    local after = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
    check('formatter ' .. case.label, ok_format and after ~= before, ok_format and after or err)
    close_buffer()
    pcall(os.remove, tmp)
  end
end

-- 10. Large-file guard -----------------------------------------------------
local large = vim.fn.tempname() .. '.cpp'
local lines = {}
for i = 1, 25000 do
  lines[i] = ('// line %05d %s'):format(i, string.rep('x', 80))
end
vim.fn.writefile(lines, large)
open(large)
check('large file is flagged', vim.b.large_file == true)
check('large file has no treesitter highlighter', vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] == nil)
check('large file LSP client is stopped', vim.wait(8000, function()
  return #vim.lsp.get_clients({ bufnr = 0 }) == 0
end, 250))
close_buffer()
pcall(os.remove, large)

-- 11. Markdown rendering / sessions ---------------------------------------
open(fixture('hello.md'))
vim.wait(1200)
check('Markdown renderer setup runs', pcall(vim.cmd, 'RenderMarkdown enable'))
vim.wait(1200)
check('Markdown rendering produces extmarks', #vim.api.nvim_buf_get_extmarks(0, -1, 0, -1, {}) > 0)
close_buffer()

check('session can be written', pcall(require('mini.sessions').write, 'nvim-spec-session'))

-- 12. Misc modules ---------------------------------------------------------
check('fzf-lua module loads', pcall(require, 'fzf-lua'))
check('gitsigns module loads', pcall(require, 'gitsigns'))
check('mini.files module loads', pcall(require, 'mini.files'))
check('mini.sessions module loads', pcall(require, 'mini.sessions'))
check('render-markdown module loads', pcall(require, 'render-markdown'))
check('doctor report has no errors', (function()
  local lines2 = require('features.doctor').report()
  for _, line in ipairs(lines2) do
    if line:match('Errors%s+none') then
      return true
    end
  end
  return false
end)())

-- 13. Dashboard -----------------------------------------------------------
local dash_ok = pcall(vim.cmd, 'Dashboard')
vim.wait(300)
check('dashboard opens', dash_ok and vim.bo.filetype == 'ministarter')
local dash_text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
check('dashboard contains Xer0 ASCII header', dash_text:find('██╗  ██╗', 1, true) ~= nil)
check('dashboard contains actions', dash_text:find('Find file', 1, true) ~= nil and dash_text:find('Health check', 1, true) ~= nil)
pcall(vim.cmd, 'bdelete!')

-- 14. Summary --------------------------------------------------------------
print(('\n%d passed, %d failed, %d skipped'):format(T.pass, T.fail, T.skip))
if T.fail > 0 then
  vim.cmd('cquit 1')
else
  vim.cmd('qa!')
end
