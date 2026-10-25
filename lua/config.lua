-- ~/.config/nvim/lua/config.lua
-- The only preference file you normally need to edit.
-- Every value here is read by exactly one feature (the feature that owns it).

local M = {
  -- Completion engine: 'blink' (full IDE feel) or 'builtin' (zero plugins).
  completion = 'blink',

  -- Format on save. Turn off globally with <leader>uf while Neovim is running.
  -- Markdown is excluded because Prettier reflows prose; use <C-S-i> manually.
  format_on_save = true,
  format_on_save_skip = { markdown = true, qf = true },

  -- Files bigger than this skip LSP/treesitter/formatting to keep the editor responsive.
  large_file_bytes = 1.5 * 1024 * 1024,

  -- Nerd Font icons (your terminal has a patched font installed).
  icons = true,

  -- Default theme. The last theme picked with :Theme is remembered in Neovim state
  -- and wins over this value on the next start.
  theme = 'catppuccin',

  -- Optional feature switches. All of your chosen extras are enabled above as
  -- core features; these remain here for future additions and easy disabling.
  optional = {
    debug = false,       -- no DAP installed; enable only if you add adapters
    test_runner = false, -- no neotest; use the terminal
  },
}

return M
