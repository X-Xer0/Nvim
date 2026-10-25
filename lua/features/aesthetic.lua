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
  local items = {}
  for _, font in ipairs(fonts) do
    items[#items + 1] = font.label .. (font_installed(font.family) and '' or '  (not installed)')
  end
  vim.ui.select(items, { prompt = 'Font (kitty)' }, function(choice)
    if not choice then
      return
    end
    for _, font in ipairs(fonts) do
      if choice:find(font.label, 1, true) == 1 then
        set_font(font.family)
        return
      end
    end
  end)
end

local function pick_aesthetic()
  local items = {}
  for _, name in ipairs(themes.names) do
    items[#items + 1] = 'Theme: ' .. themes.themes[name].label
  end
  for _, font in ipairs(fonts) do
    items[#items + 1] = 'Font:  ' .. font.label
  end
  vim.ui.select(items, { prompt = 'Aesthetic' }, function(choice)
    if not choice then
      return
    end
    local theme_label = choice:match('^Theme: (.*)$')
    if theme_label then
      for _, name in ipairs(themes.names) do
        if themes.themes[name].label == theme_label then
          themes.apply(name)
          return
        end
      end
    end
    local font_label = choice:match('^Font:%s*(.*)$')
    if font_label then
      for _, font in ipairs(fonts) do
        if font.label == font_label then
          set_font(font.family)
          return
        end
      end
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
