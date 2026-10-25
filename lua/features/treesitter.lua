-- Treesitter highlighting. Parsers are installed by `make parsers` / :TSInstallAll,
-- not downloaded silently on startup.

local M = {}

M.languages = {
  'bash',
  'c',
  'cpp',
  'css',
  'html',
  'javascript',
  'json',
  'lua',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'regex',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
}

-- Neovim filetype -> treesitter parser name.
local ft_to_lang = {
  javascriptreact = 'javascript',
  typescriptreact = 'tsx',
  sh = 'bash',
  zsh = 'bash',
  jsonc = 'json',
  ['yaml.docker-compose'] = 'yaml',
  ['yaml.gitlab'] = 'yaml',
  mdx = 'markdown',
}

for filetype, lang in pairs(ft_to_lang) do
  pcall(vim.treesitter.language.register, lang, filetype)
end

vim.pack.add({ { src = 'https://github.com/nvim-treesitter/nvim-treesitter' } })

local function parser_available(lang)
  local ok, result = pcall(vim.treesitter.language.add, lang)
  return ok and result == true
end

M.install = function()
  local ok, ts = pcall(require, 'nvim-treesitter')
  if not ok then
    return false, 'nvim-treesitter is not installed yet'
  end
  local ok_install, task_or_err = pcall(ts.install, M.languages)
  if not ok_install then
    return false, task_or_err
  end
  if task_or_err and type(task_or_err.wait) == 'function' then
    task_or_err:wait(300000)
  end
  return true
end

vim.api.nvim_create_user_command('TSInstallAll', function()
  vim.notify('Installing treesitter parsers in the background...')
  local ok, err = M.install()
  if ok then
    vim.notify('Treesitter parsers installed/updated. Reopen files to see highlighting.')
  else
    vim.notify('Treesitter install failed: ' .. tostring(err), vim.log.levels.ERROR)
  end
end, { desc = 'Install/update all treesitter parsers used by this config' })

vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    local buf = ev.buf
    if vim.b[buf].large_file then
      return
    end
    local ft = vim.bo[buf].filetype
    local lang = ft_to_lang[ft] or ft
    if not vim.tbl_contains(M.languages, lang) then
      return
    end
    if not parser_available(lang) then
      return
    end
    pcall(vim.treesitter.start, buf, lang)
  end,
})

vim.g.treesitter_languages = M.languages

return M
