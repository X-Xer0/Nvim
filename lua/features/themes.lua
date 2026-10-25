-- Five themes. Only the selected theme plugin is loaded at startup; others are
-- installed on demand (or all at once with :ThemeInstallAll / make install).
-- The chosen theme is stored in Neovim state, not in this repo.

local config = require('config')
local state = require('lib.state')

local specs = {
  catppuccin = {
    src = 'https://github.com/catppuccin/nvim',
    name = 'catppuccin',
    version = vim.version.range('2.0'),
  },
  tokyonight = {
    src = 'https://github.com/folke/tokyonight.nvim',
    version = vim.version.range('4.0'),
  },
  gruvbox = {
    src = 'https://github.com/ellisonleao/gruvbox.nvim',
    version = vim.version.range('2.0'),
  },
  kanagawa = { src = 'https://github.com/rebelot/kanagawa.nvim', name = 'kanagawa' },
  rosepine = {
    src = 'https://github.com/rose-pine/neovim',
    name = 'rose-pine',
    version = vim.version.range('3.0'),
  },
}

local themes = {
  catppuccin = {
    label = 'Catppuccin Mocha',
    color = 'catppuccin-mocha',
    setup = function()
      require('catppuccin').setup({
        flavour = 'mocha',
        transparent_background = false,
        styles = { comments = { 'italic' }, conditionals = { 'italic' } },
      })
    end,
  },
  tokyonight = {
    label = 'TokyoNight Moon',
    color = 'tokyonight-moon',
    setup = function()
      require('tokyonight').setup({
        style = 'moon',
        transparent = false,
        styles = { comments = { italic = true }, keywords = { italic = true } },
      })
    end,
  },
  gruvbox = {
    label = 'Gruvbox Dark',
    color = 'gruvbox',
    setup = function()
      require('gruvbox').setup({ contrast = 'hard', transparent_mode = false })
    end,
  },
  kanagawa = {
    label = 'Kanagawa Wave',
    color = 'kanagawa-wave',
    setup = function()
      require('kanagawa').setup({
        theme = 'wave',
        background = { dark = 'wave', light = 'lotus' },
        transparent = false,
      })
    end,
  },
  rosepine = {
    label = 'Rosé Pine',
    color = 'rose-pine-main',
    setup = function()
      require('rose-pine').setup({ variant = 'main', dark_variant = 'main' })
    end,
  },
}

local names = {}
for name in pairs(themes) do
  names[#names + 1] = name
end
table.sort(names)

local loaded = {}
local current

local function ensure(name)
  if loaded[name] then
    return true
  end
  local spec = specs[name]
  if not spec then
    return false
  end
  local ok, err = pcall(vim.pack.add, { spec })
  if not ok then
    vim.notify('Could not install theme ' .. name .. ': ' .. tostring(err), vim.log.levels.ERROR)
    return false
  end
  loaded[name] = true
  return true
end

local function apply(name, opts)
  opts = opts or {}
  local theme = themes[name]
  if not theme or not ensure(name) then
    return false
  end

  vim.opt.background = 'dark'
  local ok_setup, setup_err = pcall(theme.setup)
  if not ok_setup then
    vim.notify('Theme setup failed (' .. name .. '): ' .. setup_err, vim.log.levels.WARN)
  end

  local ok_color, color_err = pcall(vim.cmd.colorscheme, theme.color)
  if not ok_color then
    vim.notify('Could not load ' .. theme.color .. ': ' .. color_err, vim.log.levels.ERROR)
    pcall(vim.cmd.colorscheme, 'habamax')
    return false
  end

  current = name
  if not opts.quiet and config.theme ~= name then
    vim.notify('Theme: ' .. theme.label)
  end
  if not opts.no_save then
    state.update({ theme = name })
  end
  return true
end

-- Load exactly one theme at startup.
local remembered = state.get('theme', nil)
local initial = (type(remembered) == 'string' and themes[remembered]) and remembered
  or (themes[config.theme] and config.theme)
  or 'catppuccin'
if not apply(initial, { quiet = true }) then
  pcall(vim.cmd.colorscheme, 'habamax')
end

local function pick()
  local items = {}
  for _, name in ipairs(names) do
    local marker = name == current and '● ' or '  '
    items[#items + 1] = marker .. themes[name].label
  end
  vim.ui.select(items, { prompt = 'Theme' }, function(choice)
    if not choice then
      return
    end
    for _, name in ipairs(names) do
      local label = themes[name].label
      if choice == '● ' .. label or choice == '  ' .. label then
        apply(name)
        return
      end
    end
  end)
end

vim.api.nvim_create_user_command('Theme', function(args)
  if args.args ~= '' then
    apply(args.args)
  else
    pick()
  end
end, {
  nargs = '?',
  desc = 'Switch color theme',
  complete = function()
    return names
  end,
})

vim.api.nvim_create_user_command('ThemeInstallAll', function()
  local n = 0
  for _, name in ipairs(names) do
    if ensure(name) then
      n = n + 1
    end
  end
  vim.notify(('Themes installed: %d/%d'):format(n, #names))
end, { desc = 'Install all five themes' })

vim.keymap.set('n', '<leader>ut', pick, { desc = 'Theme picker' })

return {
  names = names,
  themes = themes,
  apply = apply,
  ensure_all = function()
    for _, name in ipairs(names) do
      ensure(name)
    end
  end,
  current = function()
    return current
  end,
}
