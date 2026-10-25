#!/usr/bin/env bash
# Install the small kitty key compatibility layer used by this Neovim config.
# Currently: Ctrl+Shift+E (kitty's URL-hint shortcut) is remapped to Ctrl+B,
# which opens the explorer in Neovim.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/kitty"
KITTY_CONF="$CONFIG_DIR/kitty.conf"
KEYS_CONF="$CONFIG_DIR/ide-keys.conf"
STAMP="$(date +%Y%m%d-%H%M%S)"

die() { printf 'kitty.sh: %s\n' "$*" >&2; exit 1; }

install_keys() {
  [ -d "$CONFIG_DIR" ] || die "kitty config directory not found: $CONFIG_DIR"
  cp -- "$ROOT/scripts/kitty-keys.conf" "$KEYS_CONF"
  if [ ! -f "$KITTY_CONF" ]; then
    die "kitty.conf not found: $KITTY_CONF"
  fi
  if grep -Eq '^[[:space:]]*include[[:space:]]+(\./)?ide-keys\.conf[[:space:]]*$' "$KITTY_CONF"; then
    printf 'kitty.conf already includes ide-keys.conf\n'
    return 0
  fi
  cp -a -- "$KITTY_CONF" "$KITTY_CONF.pre-ide-keys-$STAMP"
  # shellcheck disable=SC2094
  {
    printf '\n# Managed by ~/.config/nvim/scripts/kitty.sh (backup: %s)\n' "$(basename "$KITTY_CONF").pre-ide-keys-$STAMP"
    printf 'include ./ide-keys.conf\n'
  } >> "$KITTY_CONF"
  printf 'Added include to %s (backup: %s)\n' "$KITTY_CONF" "$KITTY_CONF.pre-ide-keys-$STAMP"
}

reload_kitty() {
  if pgrep -x kitty >/dev/null 2>&1; then
    pkill -USR1 -x kitty 2>/dev/null || true
    printf 'kitty reload signal sent\n'
  fi
}

case "${1:-install}" in
  install)
    install_keys
    ;;
  reload)
    reload_kitty
    ;;
  *)
    die 'usage: kitty.sh [install|reload]'
    ;;
esac
