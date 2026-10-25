-- Aesthetics: one place to change theme and terminal font.
-- Themes are Neovim plugins; fonts are managed in kitty through fonts.conf.

local themes = require('features.themes')

local fonts = {
  { family = 'JetBrainsMono Nerd Font Mono', label = 'JetBrains Mono' },
  { family = 'FiraCode Nerd Font Mono', label = 'Fira Code' },
  { family = 'CaskaydiaCove Nerd Font Mono', label = 'Cascadia Code' },
  { family = 'Hack Nerd Font Mono', label = 'Hack' },
  { family = 'FantasqueSansM Nerd Font Mono', label = 'Fantasque Sans Mono' },
}

local function font_installed(family)
  local ok, out = pcall(vim.fn.systemlist, { 'fc-match', '-f', '%{family}', family })
  if not ok or type(out) ~= 'table' or not out[1] then
    return false
  end
  return out[1]:lower():find(family:lower(), 1, true) ~= nil
end

local function set_font(family)
  if not font_installed(family) then
    vim.notify(
      ('Font %q is not installed. Run: make packages'):format(family),
      vim.log.levels.ERROR
    )
    return
  end
  local script = vim.fs.joinpath(vim.fn.stdpath('config'), 'scripts', 'fonts.sh')
  vim.system({ 'bash', script, 'set', family }, { text = true }, function(res)
    vim.schedule(function()
      if res.code == 0 then
        vim.notify('Font: ' .. family)
      else
        vim.notify('Font switch failed: ' .. (res.stderr or res.stdout or ''), vim.log.levels.ERROR)
      end
    end)
  end)
end

local function pick_font()
  vim.ui.select(fonts, {
    prompt = 'Font (kitty)',
    format_item = function(item)
      return item.label .. '  ' .. (font_installed(item.family) and '' or '(not installed)')
    end,
  }, function(choice)
    if choice then
      set_font(choice.family)
    end
  end)
end

local function pick_aesthetic()
  local items = {}
  for _, name in ipairs(themes.names) do
    items[#items + 1] = { kind = 'theme', value = name, label = 'Theme: ' .. themes.themes[name].label }
  end
  for _, font in ipairs(fonts) do
    items[#items + 1] = { kind = 'font', value = font.family, label = 'Font:  ' .. font.label }
  end
  vim.ui.select(items, {
    prompt = 'Aesthetic',
    format_item = function(item)
      return item.label
    end,
  }, function(choice)
    if not choice then
      return
    end
    if choice.kind == 'theme' then
      themes.apply(choice.value)
    else
      set_font(choice.value)
    end
  end)
end

vim.api.nvim_create_user_command('Font', function(args)
  if args.args == '' then
    pick_font()
    return
  end
  for _, font in ipairs(fonts) do
    if font.family == args.args or font.label == args.args then
      set_font(font.family)
      return
    end
  end
  vim.notify('Unknown font: ' .. args.args, vim.log.levels.ERROR)
end, {
  nargs = '?',
  desc = 'Switch kitty font',
  complete = function()
    local out = {}
    for _, font in ipairs(fonts) do
      out[#out + 1] = font.family
    end
    return out
  end,
})

vim.api.nvim_create_user_command('Aesthetic', pick_aesthetic, { desc = 'Switch theme or font' })
vim.keymap.set('n', '<leader>ua', pick_aesthetic, { desc = 'Aesthetic picker' })
