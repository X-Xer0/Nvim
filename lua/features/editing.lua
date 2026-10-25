-- Small editing helpers: text objects, auto-pairs, surround, flash jump.
-- mini.nvim is installed by features/ui.lua and reused here.

require('mini.ai').setup({ n_lines = 500 })
require('mini.pairs').setup()
require('mini.surround').setup({
  mappings = {
    add = 'gsa',
    delete = 'gsd',
    find = 'gsf',
    find_left = 'gsF',
    highlight = 'gsh',
    replace = 'gsr',
    update_n_lines = 'gsn',
  },
})

vim.pack.add({ { src = 'https://github.com/folke/flash.nvim' } })

local ok_flash, flash = pcall(require, 'flash')
if ok_flash then
  flash.setup({
    modes = {
      search = { enabled = true },
      char = { enabled = true },
    },
    label = { uppercase = false, style = 'inline' },
    jump = { jumplist = true },
  })

  -- `s` is flash (VS Code-ish "jump to"); surrounding uses the gs prefix so
  -- the two features do not fight over the `s` prefix.
  vim.keymap.set({ 'n', 'x', 'o' }, 's', function()
    flash.jump()
  end, { desc = 'Flash jump' })
end
