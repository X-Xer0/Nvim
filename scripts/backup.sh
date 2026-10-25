#!/usr/bin/env bash
# Back up existing Neovim dirs before a fresh install. Renames, never deletes.
set -euo pipefail

STAMP="$(date +%Y%m%d-%H%M%S)"
moved=0
for dir in \
  "$HOME/.config/nvim" \
  "$HOME/.local/share/nvim" \
  "$HOME/.local/state/nvim" \
  "$HOME/.cache/nvim"; do
  if [ -e "$dir" ] && [ ! -e "${dir}.pre-minimal-${STAMP}" ]; then
    # The repo itself is the config; do not move it while running from it.
    if [ "$dir" = "$HOME/.config/nvim" ] && [ "${KEEP_CONFIG:-0}" = "1" ]; then
      continue
    fi
    if pgrep -x nvim >/dev/null 2>&1; then
      echo "Close Neovim before backing up." >&2
      exit 1
    fi
    mv -- "$dir" "${dir}.pre-minimal-${STAMP}"
    printf '%-40s -> %s\n' "$dir" "${dir}.pre-minimal-${STAMP}"
    moved=$((moved + 1))
  fi
done

if [ "$moved" -eq 0 ]; then
  echo "Nothing to back up."
else
  echo "Backup stamp: $STAMP"
fi
