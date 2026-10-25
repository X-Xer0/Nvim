-- Lua, used to edit this configuration.
local runtime_lua = vim.fs.joinpath(vim.env.VIMRUNTIME or '/usr/share/nvim/runtime', 'lua')

return {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_markers = { '.luarc.json', '.luarc.jsonc', '.git' },
  settings = {
    Lua = {
      runtime = {
        version = 'LuaJIT',
        path = vim.split(package.path, ';'),
      },
      diagnostics = {
        globals = { 'vim' },
        disable = { 'missing-fields' },
      },
      workspace = {
        checkThirdParty = false,
        library = { runtime_lua },
        ignoreDir = { '.git', 'node_modules', '.venv', 'build', 'dist' },
      },
      telemetry = { enable = false },
      format = { enable = true },
    },
  },
}
