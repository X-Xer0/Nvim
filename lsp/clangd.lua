-- C / C++ (clangd is part of the `clang` package).
return {
  cmd = { 'clangd', '--background-index' },
  filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
  root_markers = {
    'compile_commands.json',
    'compile_flags.txt',
    '.clangd',
    'CMakeLists.txt',
    'Makefile',
    'meson.build',
    '.git',
  },
  settings = {
    clangd = {
      fallbackFlags = { '-std=c++20' },
    },
  },
}
