-- Python types/completion. Ruff provides lint diagnostics and formatting.
return {
  cmd = { 'pyright-langserver', '--stdio' },
  filetypes = { 'python' },
  root_markers = {
    'pyproject.toml',
    'setup.py',
    'setup.cfg',
    'requirements.txt',
    'Pipfile',
    'poetry.lock',
    '.git',
  },
  settings = {
    python = {
      analysis = {
        diagnosticMode = 'openFilesOnly',
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        typeCheckingMode = 'standard',
        exclude = {
          '**/node_modules',
          '**/.venv',
          '**/venv',
          '**/__pycache__',
          '**/build',
          '**/dist',
        },
      },
    },
  },
}
