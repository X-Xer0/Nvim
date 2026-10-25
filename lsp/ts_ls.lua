-- TypeScript / JavaScript / TSX / JSX.
return {
  cmd = { 'typescript-language-server', '--stdio' },
  filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
  init_options = { hostInfo = 'neovim' },
  settings = {
    typescript = { tsserver = { maxTsServerMemory = 2048 } },
    javascript = { tsserver = { maxTsServerMemory = 2048 } },
  },
}
