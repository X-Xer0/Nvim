# Cheatsheet

Leader is **Space**. VS Code-style keys where kitty lets them through; leader/F
key fallbacks for the rest.

## The important VS Code-style keys

| Key | Action |
|---|---|
| `Ctrl+P` | Quick open files |
| `Ctrl+F` | Find in current file (fuzzy lines) |
| `Ctrl+G` | Go to line |
| `Ctrl+S` | Save (normal/insert/visual) |
| `Ctrl+/` | Toggle comment (`Ctrl+Shift+/` is used by kitty; this is plain Ctrl+/) |
| `Ctrl+.` | Code action (in LSP buffers) |
| `F1` | Command palette |
| `F2` | Rename symbol (LSP) |
| `F12` | Go to definition (LSP) |
| `Shift+F12` | Find references (LSP) |
| `F8` / `Shift+F8` | Next/previous diagnostic |
| `Ctrl+Shift+M` | Document diagnostics picker |
| `Ctrl+Shift+G` | Git status picker |
| `Ctrl+Shift+E` | Toggle explorer (kitty maps this to Ctrl+B) |
| `Ctrl+Shift+I` | Format buffer |
| `Ctrl+B` | Toggle explorer |
| `` Ctrl+` `` | Toggle terminal split |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next/previous buffer |
| `Alt+W` | Close buffer |
| `Alt+h/j/k/l` | Move between windows |

Insert-mode completion: **Tab** selects/accepts the current item and otherwise
indents; `Ctrl+Space` opens completion; `Ctrl+N`/`Ctrl+P` navigate. `Enter` is
left alone so mini.pairs can handle newlines correctly.

> VS Code's `Ctrl+W` (close editor) cannot be used because `Ctrl+W` is Vim's
> window prefix. Use `Alt+W` or `<leader>bd`. `Ctrl+Z` remains Vim's suspend/undo
> behavior rather than VS Code undo.

## kitty-reserved keys

kitty captures these before Neovim sees them. The fallbacks below are primary in
this config:

| VS Code key | kitty action | Use here |
|---|---|---|
| `Ctrl+Shift+P` | hints prefix | `F1` |
| `Ctrl+Shift+F` | move window forward | `<leader>fg` |
| `Ctrl+Shift+H` | scrollback pager | `<leader>sr` |
| `Ctrl+Shift+O` | pass selection | `<leader>ss` |
| `Ctrl+Shift+S` | paste selection | `Ctrl+S` / `<leader>w` |
| `Ctrl+Shift+T` | new tab | `<leader>ut` |
| `Ctrl+Shift+W` | close tab | `Alt+W` / `<leader>bd` |
| `Ctrl+Shift+C/V` | copy/paste | normal terminal behavior |

## Leader groups

| Prefix | Group | Examples |
|---|---|---|
| `<leader>a` | Aesthetic | `ua` one picker for theme/font |
| `<leader>b` | Buffer | `bd` close, `bb` alternate |
| `<leader>c` | Code | `ca` action, `cr` rename, `cf` format, `co` organize imports |
| `<leader>e` | Explorer | toggle mini.files |
| `<leader>f` | Find | `ff` files, `fg` grep, `fb` buffers, `fr` recent, `fh` help, `fk` keymaps, `fc` commands |
| `<leader>g` | Git | `gg` status, `ghs` stage hunk, `ghr` reset hunk, `ghp` preview, `ghb` blame, `ghd` diff |
| `<leader>q` | Sessions | `qs` save, `ql` load/select, `qd` delete |
| `<leader>s` | Search / Symbols | `ss` document symbols, `sS` workspace symbols, `sr` project replace, `st` TODOs |
| `<leader>t` | Terminal | `tt` toggle |
| `<leader>u` | UI / Toggles | `ua` aesthetic, `ut` theme, `uf` format-on-save, `uh` inlay hints, `un` numbers, `uw` wrap, `us` spell |
| `<leader>x` | Diagnostics | `xx` workspace, `xd` document |

## LSP (native defaults + additions)

| Key | Action |
|---|---|
| `K` | Hover |
| `gd` / `gD` | Definition / declaration |
| `grn` | Rename |
| `gra` | Code action |
| `grr` | References |
| `gri` | Implementation |
| `grt` | Type definition |
| `gO` | Document symbols (built-in; `gs`-free) |
| `[d` / `]d` | Previous/next diagnostic in buffer |
| `Ctrl+Space` | Completion menu (blink) |
| `<leader>uh` | Toggle inlay hints |
| `<leader>co` | Organize imports via code action |

Signature help is shown automatically by blink.cmp; the native `Ctrl+S` insert
mapping is intentionally shadowed by "save file" to match VS Code.

## Editing

| Key | Action |
|---|---|
| `gc` / `gcc` / visual `gc` | Comment toggle (built-in) |
| `s` | Flash jump (overrides `s` substitute; use `cl` for substitute) |
| `gsa` / `gsd` / `gsr` | Surround add/delete/replace |
| `gsf` / `gsF` / `gsh` | Surround find/find-left/highlight |
| `af`/`if`, `ac`/`ic`, `aa`/`ia` | mini.ai text objects |
| `%`, `ci"`, etc. | Native Vim text objects still work |
| `<C-s>` | Save |
| `<Esc>` | Clear search highlight |
| `u` / `Ctrl+r` | Undo / redo |

## Files / buffers / terminal

| Key | Action |
|---|---|
| `Ctrl+P` / `<leader>ff` | Files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Buffers |
| `<leader>fr` | Recent files |
| `<leader>fh` | Help tags |
| `Ctrl+B` / `Ctrl+Shift+E` / `<leader>e` | Explorer (`Enter`/`Tab` opens files) |
| `Ctrl+Tab` / `]b` / `[b` | Buffer navigation |
| `Alt+W` / `<leader>bd` | Close buffer |
| `` Ctrl+` `` / `<leader>tt` | Terminal |
| `Alt+h/j/k/l` | Window navigation |
| `<leader>sv` / `<leader>sh` / `<leader>sx` | Split right / split below / close window |

## Git

| Key | Action |
|---|---|
| `Ctrl+Shift+G` / `<leader>gg` | Git status picker |
| `]h` / `[h` | Next/previous hunk |
| `<leader>ghs` | Stage hunk |
| `<leader>ghr` | Reset hunk |
| `<leader>ghu` | Undo stage hunk |
| `<leader>ghp` | Preview hunk |
| `<leader>ghb` | Blame line |
| `<leader>ghd` | Diff this file |
| `<leader>gS` / `<leader>gR` | Stage/reset buffer |

No lazygit or Neogit is installed. Use the terminal for commit/push, or add
lazygit yourself and a keymap.

## Sessions, Markdown, TODO, Replace

| Key / command | Action |
|---|---|
| `<leader>qs` | Save session for current directory |
| `<leader>ql` | Select/load a session |
| `<leader>qd` | Delete a session |
| `<leader>um` | Toggle in-buffer Markdown rendering |
| `<leader>up` / `:Preview` | Preview image/PDF |
| `<C-p>` in explorer | Preview image/PDF under cursor |
| `<leader>st` / `:Todo` | Search TODO/FIXME/HACK/NOTE/XXX |
| `<leader>sr` / `:Replace` | Project-wide search/replace (grug-far) |
| `:Format` | Format current buffer |
| `:Aesthetic` | Theme or font picker |
| `:Theme` | Theme picker |
| `:Font` | kitty font picker |
| `:Dashboard` / `<leader>?` | Xer0 landing page |
| `:ConfigDoctor` | Health report |
| `:TSInstallAll` | Install/update all treesitter parsers |

## Aesthetic

Five themes: Catppuccin Mocha, TokyoNight Moon, Gruvbox Dark, Kanagawa Wave,
Rosé Pine. Five fonts: JetBrains Mono, Fira Code, Cascadia Code, Hack,
Fantasque Sans Mono. `:Aesthetic` gives one list; `<leader>ua` opens it.
Theme choice persists; font choice writes `~/.config/kitty/fonts.conf` and
reloads kitty.

## Useful built-in commands

- `:checkhealth` — full Neovim health.
- `:ConformInfo` — formatter status.
- `:messages` — recent messages/errors.
- `:LspLog` — LSP log.
- `:restart` — restart Neovim (0.12).
- `:TSInstallAll` — parsers used by this config.
