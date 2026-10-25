-- YAML from yaml-language-server.
return {
  cmd = { 'yaml-language-server', '--stdio' },
  filetypes = { 'yaml', 'yaml.docker-compose', 'yaml.gitlab' },
  root_markers = { '.git', '.yamllint', '.yamllint.yml', '.yamllint.yaml' },
  settings = {
    yaml = {
      validate = true,
      format = { enable = false },
      hover = true,
      completion = true,
      schemas = {},
    },
    redhat = { telemetry = { enabled = false } },
  },
}
