-- Shell scripts: bash-language-server + shellcheck diagnostics.
return {
  cmd = { 'bash-language-server', 'start' },
  filetypes = { 'sh', 'bash', 'zsh' },
  root_markers = { '.git', '.bashrc', '.zshrc' },
  settings = {
    bashIde = {
      shellcheckPath = 'shellcheck',
      shfmt = { path = 'shfmt' },
    },
  },
}
