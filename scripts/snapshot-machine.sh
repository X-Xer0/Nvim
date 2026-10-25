#!/usr/bin/env bash
# Record the machine state that the Neovim install must not change.
# Run before installing/updating; `make verify` compares against it.
set -euo pipefail

BASELINE="${HOME}/.local/state/nvim-minimal-baseline"
mkdir -p "$BASELINE"

FILES=(
  "$HOME/.zshrc"
  "$HOME/.zshenv"
  "$HOME/.zprofile"
  "$HOME/.bashrc"
  "$HOME/.gitconfig"
  "$HOME/.config/hypr/UserConfigs/01-UserDefaults.conf"
  "$HOME/.config/kitty/kitty.conf"
  "$HOME/.viminfo"
  "/usr/bin/nvim"
  "/usr/bin/vim"
)

: > "$BASELINE/files.sha256"
for f in "${FILES[@]}"; do
  if [ -f "$f" ]; then
    sha256sum -- "$f" >> "$BASELINE/files.sha256"
  fi
done

pacman -Qq | sort > "$BASELINE/packages.txt"
printf '%s\n' "${EDITOR:-}" > "$BASELINE/editor.txt"
date -Is > "$BASELINE/taken-at.txt"

{
  printf 'nvim_clean=%s\n' "$(nvim --clean --headless -i NONE +qa >/dev/null 2>&1; echo $?)"
  printf 'vim_es=%s\n' "$(vim -es -i NONE +q >/dev/null 2>&1; echo $?)"
  printf 'zsh_i=%s\n' "$(zsh -i -c exit >/dev/null 2>&1; echo $?)"
} > "$BASELINE/commands.txt"

echo "Baseline saved to $BASELINE"
cat "$BASELINE/commands.txt"
