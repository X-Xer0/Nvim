-- Landing page / dashboard.
-- Uses mini.starter (part of the already-installed mini.nvim suite) so this
-- adds no plugin. Shows on `nvim` with no file arguments; :Dashboard reopens it.

local config = require('config')
local starter = require('mini.starter')

-- ANSI Shadow "Xer0".
local header_lines = {
  '██╗  ██╗███████╗██████╗  ██████╗ ',
  '╚██╗██╔╝██╔════╝██╔══██╗██╔═████╗',
  ' ╚███╔╝ █████╗  ██████╔╝██║██╔██║',
  ' ██╔██╗ ██╔══╝  ██╔══██╗████╔╝██║',
  '██╔╝ ██╗███████╗██║  ██║╚██████╔╝',
  '╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ',
  '       minimal IDE  ·  native LSP  ·  <leader>fk keys',
}

local palette = {
  '#89b4fa', -- blue
  '#b4befe', -- lavender
  '#cba6f7', -- mauve
  '#f5c2e7', -- pink
  '#f38ba8', -- red
  '#fab387', -- peach
}

-- Colour each ASCII header row separately.
local function color_header(content)
  local header_index = 0
  for _, line in ipairs(content) do
    for _, unit in ipairs(line) do
      if unit.type == 'header' then
        header_index = header_index + 1
        if header_index <= 6 then
          local group = 'Xer0Header' .. header_index
          vim.api.nvim_set_hl(0, group, {
            fg = palette[((header_index - 1) % #palette) + 1],
            bold = true,
          })
          unit.hl = group
        else
          unit.hl = 'MiniStarterFooter'
        end
      end
    end
  end
  return content
end

local icons = config.icons
local function label(icon, text)
  return (icons and (icon .. '  ') or '') .. text
end

local items = {
  { name = label('󰈞', 'Find file'), action = 'lua require("fzf-lua").files()', section = 'Open' },
  { name = label('󰱽', 'Live grep'), action = 'lua require("fzf-lua").live_grep()', section = 'Open' },
  { name = label('󰋚', 'Recent files'), action = 'lua require("fzf-lua").oldfiles()', section = 'Open' },
  { name = label('󰝒', 'New file'), action = 'enew', section = 'Open' },
  { name = label('󰉋', 'Explorer'), action = 'lua require("mini.files").open(vim.fn.getcwd(), false)', section = 'Work' },
  { name = label('󰛔', 'Search & replace'), action = 'Replace', section = 'Work' },
  { name = label('󰄬', 'TODOs'), action = 'Todo', section = 'Work' },
  { name = label('󰏘', 'Theme'), action = 'Theme', section = 'Work' },
  { name = label('󰚰', 'Health check'), action = 'ConfigDoctor', section = 'Work' },
}

starter.setup({
  items = items,
  header = table.concat(header_lines, '\n'),
  footer = '',
  content_hooks = {
    starter.gen_hook.adding_bullet('▍'),
    color_header,
    starter.gen_hook.aligning('center', 'center'),
  },
  evaluate_single = true,
  silent = true,
})

vim.api.nvim_create_user_command('Dashboard', function()
  starter.open()
end, { desc = 'Open the Xer0 landing page' })

vim.keymap.set('n', '<leader>?', function()
  starter.open()
end, { desc = 'Dashboard' })

vim.g.dashboard_header = table.concat(header_lines, '\n')
vim.g.dashboard_open = function()
  starter.open()
end
