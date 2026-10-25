#!/usr/bin/env bash
# Restore the most recent pre-minimal backup of Neovim data/state/cache.
# This does NOT restore an old config (there was none in this setup); the git
# repo at ~/.config/nvim stays.
set -euo pipefail

if pgrep -x nvim >/dev/null 2>&1; then
  echo "Close Neovim before rolling back." >&2
  exit 1
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
found=0
for base in "$HOME/.local/share/nvim" "$HOME/.local/state/nvim" "$HOME/.cache/nvim"; do
  # shellcheck disable=SC2012
  latest="$(ls -dt "${base}".pre-minimal-* 2>/dev/null | head -n1 || true)"
  [ -z "$latest" ] && continue
  found=1
  if [ -e "$base" ]; then
    mv -- "$base" "${base}.minimal-current-${STAMP}"
  fi
  mv -- "$latest" "$base"
  printf 'Restored %s\n' "$base"
done

if [ "$found" -eq 0 ]; then
  echo "No .pre-minimal backups found." >&2
  exit 1
fi
echo "Rollback done. Start Neovim and run :checkhealth."
