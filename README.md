<h1 align="center">Nvim</h1>

<p align="center">A small, hand-written Neovim configuration for Neovim 0.12 and later on Arch Linux.</p>

---

[Quick start](#quick-start) · [What is inside](#what-is-inside) · [Project layout](#project-layout)

---

This is a personal editor setup built on Neovim's built-in LSP, Treesitter,
completion, and plugin support, instead of a larger distribution. It is for
the owner’s own machine, and for anyone who wants a small config they can
read and change one file at a time.

## Quick start

Install this repository at `~/.config/nvim`, then use the `Makefile` targets:

```bash
git clone https://github.com/X-Xer0/Nvim.git ~/.config/nvim
cd ~/.config/nvim
make packages
make install
make test
```

Gotcha: this needs Neovim 0.12 or later, and `make packages` is the only step
that uses `sudo` — it installs Arch packages for the language servers,
formatters, and fonts. Run `make doctor` for a health report, `make e2e` for
a real terminal smoke test, and `make bench` for a startup benchmark.

## What is inside

- [lua/features](lua/features): one Lua file per feature, such as completion,
  formatting, Git, the file picker, the explorer, themes, and the file preview.
  Preferences live in [lua/config.lua](lua/config.lua), and
  [init.lua](init.lua) is the list of features that load.
- [lsp](lsp): one small file per language server, for example clangd, lua_ls,
  pyright, ruff, ts_ls, HTML, CSS, JSON, and YAML.
- [CHEATSHEET.md](CHEATSHEET.md): the key mappings.
- [scripts](scripts): install, health-check, backup, snapshot, and rollback
  scripts used by the `Makefile`.
- [tests](tests): headless tests, an end-to-end test, and a startup benchmark.
  `make test`, `make e2e`, and `make bench` run them.
- [nvim-pack-lock.json](nvim-pack-lock.json): the pinned plugin revisions.

Inside Neovim, `:ConfigDoctor` and `:checkhealth` report problems, and
`:Aesthetic` switches theme and font. To add a feature, copy
[lua/features/_template.lua](lua/features/_template.lua), fill it in, and add
its name to the list in `init.lua`.

## Project layout

```
Nvim/
├── init.lua      # entry point and feature list
├── lua/          # config, helpers, and feature files
├── lsp/          # one file per language server
├── scripts/      # install and maintenance scripts
├── tests/        # headless tests and benchmarks
└── Makefile      # packages, install, test, doctor, and other targets
```

`make help` lists every available target. Plugin revisions are pinned in
`nvim-pack-lock.json`, and `make update` is the interactive way to move them.
