-- ~/.config/nvim/init.lua
-- Entry point only. Read this file, then lua/config.lua, then lua/features/*.
--
-- Layout:
--   lua/config.lua        all user preferences (theme, completion, format-on-save, ...)
--   lua/features/*.lua    one file per feature; plugins are declared at the top of the file
--   lsp/*.lua             one file per language server
--
-- Add a feature: copy lua/features/_template.lua, fill it, add its name below.
-- Remove a feature: delete its name below (and optionally the file).

if vim.fn.has('nvim-0.12') == 0 then
  vim.notify(
    'This configuration needs Neovim 0.12+ (native vim.pack / vim.lsp.config). Found: '
      .. tostring(vim.version()),
    vim.log.levels.ERROR
  )
  return
end

-- Faster Lua startup after the first run. Harmless if the cache is cold.
pcall(vim.loader.enable)

-- Collect errors instead of aborting the whole editor. `:ConfigDoctor` reports them.
vim.g.config_errors = {}

local features = {
  'options',    -- editor options and autocommands
  'keymaps',    -- VS Code-style keys plus terminal-safe fallbacks
  'themes',     -- five themes + :Theme picker (persistent)
  'ui',         -- mini.icons, which-key, statusline
  'editing',    -- mini.ai, mini.pairs, mini.surround, flash
  'completion', -- blink.cmp (or built-in fallback via lua/config.lua)
  'lsp',        -- native LSP, diagnostics, LSP keymaps
  'picker',     -- fzf-lua: files, grep, symbols, diagnostics, commands
  'treesitter', -- highlighting/parsers
  'format',     -- conform.nvim + format-on-save
  'git',        -- gitsigns
  'explorer',   -- mini.files
  'preview',    -- image/PDF preview (kitty graphics)
  'replace',    -- grug-far
  'sessions',   -- mini.sessions
  'markdown',   -- render-markdown
  'todo',       -- TODO/FIXME search and highlight (no plugin)
  'aesthetic',  -- :Aesthetic / :Font (themes + kitty fonts)
  'doctor',     -- :ConfigDoctor
  'dashboard',  -- mini.starter landing page (no extra plugin)
}

for _, name in ipairs(features) do
  local ok, err = pcall(require, 'features.' .. name)
  if not ok then
    table.insert(vim.g.config_errors, ('%s: %s'):format(name, err))
  end
end

if #vim.g.config_errors > 0 then
  vim.schedule(function()
    vim.notify(
      ('%d feature(s) failed to load. Run :ConfigDoctor for details.'):format(#vim.g.config_errors),
      vim.log.levels.ERROR
    )
  end)
end
