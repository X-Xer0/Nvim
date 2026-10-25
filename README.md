# Small IDE for Neovim

A deliberately small, hand-written Neovim configuration for **Neovim 0.12+** on
**Arch Linux**. Repository: `git@github.com:X-Xer0/Nvim.git`. Built around native LSP/treesitter/completion APIs instead of a
distribution, with a hard plugin budget, real tests, and plain git for rollback.

- **Machine:** Arch, Neovim REDACTED-VERSION, kitty, Hyprland (works anywhere Neovim does)
- **Core plugins:** 7 (fzf-lua, gitsigns, conform, nvim-treesitter, mini.nvim,
  which-key, blink.cmp)
- **Requested extras:** grug-far, flash, render-markdown, image/PDF preview,
  and a mini.starter landing page — still under 20 repos including five themes
- **No** LazyVim/NvChad/AstroNvim, Mason, noice, bufferline, heavyweight dashboard
  plugins, snacks, telescope, nvim-cmp, or nvim-lspconfig
- **Measured on this laptop** (REDACTED-CPU): headless median ~136 ms, TUI median
  ~248 ms under normal desktop load (numbers vary with desktop load)
- **Verified on this machine:** 113/113 headless tests pass, all 12 language
  servers attach, all 6 formatters work, real-TUI smoke test passes, machine
  integrity check is clean

## What you get

| Area | Implementation |
|---|---|
| LSP | Native `vim.lsp` with one plain file per server in [`lsp/`](lsp/) |
| Completion | [blink.cmp v1](https://github.com/Saghen/blink.cmp) pinned to v1.10.2; built-in fallback |
| Finder | [fzf-lua](https://github.com/ibhagwan/fzf-lua): files, grep, buffers, symbols, diagnostics, commands |
| Syntax | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) main branch + native highlighter |
| Git | [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim): hunks, stage/reset, blame |
| Formatting | [conform.nvim](https://github.com/stevearc/conform.nvim): clang-format, ruff, stylua, prettier, shfmt |
| Editing | Built-in `gc`, snippets, [mini.ai/pairs/surround](https://github.com/nvim-mini/mini.nvim), flash |
| UI | five themes, one Nerd Font icon provider, minimal custom statusline, which-key |
| Extras | mini.files explorer with Enter/Tab open, image/PDF preview, grug-far replace, sessions, Markdown rendering, TODO picker |
| Plugins | Built-in `vim.pack` + committed [`nvim-pack-lock.json`](nvim-pack-lock.json) |
| Tests | Headless acceptance + real-TUI smoke + startup benchmark + machine-integrity check |

Language servers/formatters: clangd, lua_ls, pyright + ruff, ts_ls, HTML, CSS,
JSON, marksman, yaml-language-server, bash-language-server + shellcheck, taplo.
Install them with one command (below).

## Install

```bash
cd ~/.config/nvim

# 1. Arch packages: language servers, formatters, five coding fonts.
#    This is the only sudo step. Review the list; no AUR/Mason.
make packages

# 2. Install/update plugins + treesitter parsers, add the kitty fonts include,
#    and run the headless test suite.
make install

# 3. Sanity checks
make doctor
make test
make e2e
make bench

# 4. Prove nothing else changed (uses the baseline recorded below)
make snapshot   # only on a fresh machine, BEFORE make install
make verify
```

> This repository is installed directly at `~/.config/nvim`. The previous
> LazyVim/Mason plugin binaries were removed after verification; a 64 KB
> archive of the old undo/session/shada state is kept in `~/.local/share/`.
> See **Rollback**.

## Daily use

```bash
nvim                  # edit
nvim .                # edit a project
nvim file.cpp         # edit a file
```

Inside Neovim:

| Command | Purpose |
|---|---|
| `:ConfigDoctor` | one-screen health report (errors, plugins, LSPs, parsers, formatters) |
| `:checkhealth` | full Neovim/provider/LSP/treesitter health |
| `:Aesthetic` | switch theme or kitty font with one picker |
| `:Theme` | switch among five themes (remembered across restarts) |
| `:Font` | switch among five coding fonts (kitty live reload) |
| `:Replace` | project-wide search/replace (grug-far) |
| `:Todo` | search TODO/FIXME/HACK/NOTE/XXX |
| `:Format` | format current buffer |
| `<leader>qs` / `<leader>ql` | save / load a session |

Key map: [`CHEATSHEET.md`](CHEATSHEET.md).

## Structure

Only three places matter for day-to-day changes:

```text
~/.config/nvim/
├── init.lua                 # feature list; version guard; error collection
├── lua/
│   ├── config.lua           # ALL preferences: theme, completion, format-on-save, icons
│   ├── lib/
│   │   └── state.lua        # remembers theme choice
│   └── features/            # one file per feature
│       ├── options.lua      # editor options and autocommands
│       ├── keymaps.lua      # editor-wide keys
│       ├── themes.lua       # five themes, lazy-loaded
│       ├── ui.lua           # icons, which-key, statusline
│       ├── editing.lua      # mini.ai/pairs/surround, flash
│       ├── completion.lua   # blink or built-in
│       ├── lsp.lua          # native LSP + diagnostics + LSP keymaps
│       ├── picker.lua       # fzf-lua
│       ├── treesitter.lua   # parsers + highlighting
│       ├── format.lua       # conform + format-on-save
│       ├── git.lua          # gitsigns
│       ├── explorer.lua     # mini.files
│       ├── preview.lua      # image/PDF preview via kitty graphics
│       ├── replace.lua      # grug-far
│       ├── sessions.lua     # mini.sessions
│       ├── markdown.lua     # render-markdown
│       ├── todo.lua         # TODO highlight/search (no plugin)
│       ├── aesthetic.lua    # :Aesthetic / :Font
│       ├── doctor.lua       # :ConfigDoctor
│       ├── dashboard.lua    # ASCII Xer0 landing page (mini.starter)
│       └── _template.lua    # copy me to add a feature
├── lsp/                     # one file per language server
├── scripts/                 # install, doctor, backups, machine checks
├── tests/                   # specs, fixtures, pty smoke, benchmark
├── Makefile
├── README.md                # this file
├── CHEATSHEET.md            # keys and commands
└── nvim-pack-lock.json      # pinned plugin revisions (commit this)
```

Rules:

- One responsibility per file, normally under ~120 lines.
- Every plugin a feature needs is declared at the **top of that feature file**.
- `init.lua` is the only feature list. Comment a name to disable a feature.
- Adding a feature = copy [`lua/features/_template.lua`](lua/features/_template.lua),
  fill it, add its name to `init.lua`.
- No hidden `after/` scripts, no framework inheritance, no plugin-manager magic.

## Add a feature

1. Copy the template:

   ```bash
   cp lua/features/_template.lua lua/features/my_thing.lua
   ```

2. Write it. Declare plugins at the top:

   ```lua
   vim.pack.add({ { src = 'https://github.com/owner/plugin' } })
   require('plugin').setup({})
   vim.keymap.set('n', '<leader>mt', function()
     vim.notify('my thing')
   end, { desc = 'My thing' })
   ```

3. Add `'my_thing'` to the `features` table in [`init.lua`](init.lua).

Disable it by commenting that one line. Remove it by deleting the file and the
line. `:ConfigDoctor` shows what loaded and what failed.

## Add a language server

1. Create `lsp/name.lua`:

   ```lua
   return {
     cmd = { 'my-server', '--stdio' },
     filetypes = { 'myft' },
     root_markers = { '.git', 'my-project-file' },
   }
   ```

2. Add it to the `servers` table in [`lua/features/lsp.lua`](lua/features/lsp.lua)
   with its executable name:

   ```lua
   myserver = { exe = 'my-server' },
   ```

3. Install the server however you prefer. If it is in the Arch repos, add it to
   [`scripts/install-packages.sh`](scripts/install-packages.sh) and run
   `make packages`. Missing servers are skipped with a warning; they never break
   editing.

## Themes, fonts, icons

- Five themes: Catppuccin Mocha, TokyoNight Moon, Gruvbox Dark, Kanagawa Wave,
  Rosé Pine. `:Theme` (or `<leader>ut`) picks one and remembers it in
  `~/.local/state/nvim/minimal.json`.
- Five fonts: JetBrains Mono, Fira Code, Cascadia Code, Hack, Fantasque Sans
  Mono (all Nerd Font patched). `:Font` (or `:Aesthetic`) rewrites
  `~/.config/kitty/fonts.conf` and sends kitty a reload signal. The include was
  added once, with a backup, by `scripts/fonts.sh install`.
- Icons: one provider, mini.icons, because all Nerd Fonts use the same private
  use area. Icons follow the active theme; there is no meaningful "five icon
  packs" switch in Neovim. If you want a second provider (nvim-web-devicons)
  added, open `lua/features/ui.lua`; `mini.icons` already provides a devicons
  compatibility shim for plugins that ask for it.
- The old kitty config is backed up next to it as
  `kitty.conf.pre-minimal-<timestamp>`.

## Formatting

- Format-on-save is **on** for code, **off** for Markdown (Prettier reflows
  prose). Toggle with `<leader>uf`.
- `<C-S-i>`, `<M-S-f>`, or `<C-c>f` formats manually.
- Formatters: clang-format (C/C++), ruff_format (Python), stylua (Lua),
  prettier (JS/TS/HTML/CSS/JSON/YAML/Markdown), shfmt (shell). TOML falls back
  to the taplo LSP.
- `:ConformInfo` shows what conform sees.

## Landing page

Starting `nvim` with no file arguments opens the dashboard: large colour-graded
ASCII **Xer0**, quick actions for finding files, live grep, recent files, new
file, explorer, replace, TODOs, themes, and health. `:Dashboard` or
`<leader>?` opens it again. It uses `mini.starter`, already part of mini.nvim, so
it adds no plugin.

## Explorer and previews

- `Ctrl+B` (or `<leader>e`) toggles mini.files. `Ctrl+Shift+E` also works because
  `scripts/kitty.sh` maps kitty's URL-hint shortcut to Ctrl+B. `Enter`/`Tab`
  open a file and close the explorer; `l`/`L` are the mini.files native
  equivalents. Directories open with the same keys.
- Text files preview automatically in the explorer's preview pane.
- Put the cursor on an image or PDF in the explorer and press `Ctrl+P`, or run
  `:Preview` / `<leader>up`, to open a floating preview. Images render through
  kitty's graphics protocol; PDFs show page 1 (rasterized with `pdftoppm`).
  `q`/`Esc` closes the preview.
- In mini.files, `<C-p>` is a buffer-local preview key; it does not conflict with
  the global quick-open `Ctrl+P`.
- ImageMagick (`magick`/`identify`) and poppler (`pdftoppm`) are already in the
  package list; no extra packages are needed.
- `scripts/kitty.sh` adds `~/.config/kitty/ide-keys.conf`, mapping kitty's
  `Ctrl+Shift+E` to `Ctrl+B` so the VS Code shortcut works. Both kitty includes
  (`fonts.conf`, `ide-keys.conf`) are backed up next to `kitty.conf`.

## LSP notes

- pyright runs with `diagnosticMode = openFilesOnly` so big Python repos do not
  freeze the editor. ruff runs beside it for fast lint/code actions.
- Semantic tokens are disabled; treesitter does highlighting. Inlay hints are
  off by default; toggle with `<leader>uh`.
- Large files (>1.5 MB) skip LSP, treesitter, and format-on-save automatically;
  `vim.b.large_file` is set and the LSP client is detached.
- `vim.diagnostic` shows signs plus WARN/ERROR virtual text; `update_in_insert`
  is off.

## Tests and safety

| Command | What it does |
|---|---|
| `make test` | Headless spec: 113 checks — options, 16 plugins, keymaps, themes, parsers, 12 LSP servers, diagnostics, 6 formatters, Markdown, sessions, image/PDF command, dashboard, large-file guard |
| `make e2e` | Real pty TUI: starts Neovim, opens a C++ file, quits cleanly |
| `make bench` | Median headless/TUI startup and plugin count |
| `make doctor` | Tool/LSP/formatter/font report; `make doctor-strict` exits non-zero if tools are missing |
| `make snapshot` | Records hashes of shell/Hyprland/Git/kitty/Vim files + package list; run **before** changes |
| `make verify` | Compares against the snapshot, checks no packages were removed, and confirms `nvim --clean`, `vim`, and `zsh -i` still work |
| `make rollback` | Restores pre-minimal dirs when a fresh-install backup exists; after this install's cleanup, use git + the state archive described below |

The install does not touch system Neovim, Vim, shell rc files, Hyprland config,
Git config, or `~/.viminfo`. The only sudo step is `make packages`, and it only
adds packages from the official Arch repositories. `make verify` is the proof.

Test isolation: `tests/run.sh` uses fresh `XDG_STATE_HOME`/`XDG_CACHE_HOME` under
`/tmp`, so your undo history, sessions, and theme choice are not touched.

## Updating

```bash
# Plugins: opens vim.pack's review buffer; write to confirm, quit to cancel.
make update

# Parsers after a plugin update (nvim-treesitter recommends keeping them in sync)
make parsers

# Re-run everything
make test && make bench
```

The lockfile is committed. `make update` is the only thing that moves plugin
revisions; there is no auto-update on startup.

## Rollback / uninstall

Before this setup was written, the old LazyVim/Mason data was backed up and kept
until the new setup passed verification, then removed. No old plugin/Mason
binaries remain (the removal freed ~868 MB). The only retained old data is a
small archive of user-owned state:

```text
~/.local/share/nvim-pre-minimal-state-REDACTED-TIMESTAMP.tar.gz   (64 KB)
  └── old undo/, sessions/, shada/ from LazyVim
```

Inspect or extract it with:

```bash
tar -tzf ~/.local/share/nvim-pre-minimal-state-*.tar.gz | head
tar -xzf ~/.local/share/nvim-pre-minimal-state-*.tar.gz -C ~/.local/state
```

Config rollback is plain git:

```bash
cd ~/.config/nvim
git log --oneline
git checkout <commit> -- .
```

`make rollback` still works if you install on another machine and keep the
`*.pre-minimal-*` dirs from `scripts/backup.sh`; after this install's cleanup
there are none. `make backup` creates them before a future reinstall.

To uninstall completely:

```bash
rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
# optionally remove the old-state archive too
```

The kitty fonts include and backup live in `~/.config/kitty/`; remove
`include ./fonts.conf` and `fonts.conf` to undo the font switcher. `~/.viminfo`
was never touched.

## Troubleshooting

1. `:ConfigDoctor` — config errors, plugin count, missing servers/formatters,
   parsers, tool status.
2. `:checkhealth` — Neovim's own LSP/treesitter/provider checks.
3. `:messages` — startup and runtime errors.
4. `:ConformInfo` — why a format did/didn't run.
5. `:LspLog` (or `~/.local/state/nvim/lsp.log`) — server startup failures.
6. `make verify` — prove unrelated files/packages are unchanged.
7. `make test` — reproduce a boot or feature failure headlessly.

If a feature file is broken, comment its name in `init.lua`; Neovim still starts,
and `:ConfigDoctor` shows the error instead of hiding it.

## Why not LazyVim?

Because the request was a small setup that is easy to read and fix, does not lag,
and contains exactly the features that are used. A distribution adds a framework,
dozens of defaults, and upgrade surface. This config is ~20 feature files and a
single list; every shortcut lives next to the feature it belongs to.
