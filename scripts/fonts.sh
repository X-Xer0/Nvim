#!/usr/bin/env bash
# Manage the coding fonts used by kitty without editing kitty.conf repeatedly.
#
#   bash scripts/fonts.sh install      # add `include ./fonts.conf` once (backed up)
#   bash scripts/fonts.sh list
#   bash scripts/fonts.sh current
#   bash scripts/fonts.sh set "FiraCode Nerd Font Mono"
#
# The actual font-family list is also used by :Font / :Aesthetic in Neovim.
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/kitty"
KITTY_CONF="$CONFIG_DIR/kitty.conf"
FONTS_CONF="$CONFIG_DIR/fonts.conf"
FONT_SIZE="${FONT_SIZE:-14.0}"
NO_RELOAD="${FONTS_NO_RELOAD:-0}"
STAMP="$(date +%Y%m%d-%H%M%S)"

FONTS=(
  "JetBrainsMono Nerd Font Mono"
  "FiraCode Nerd Font Mono"
  "CaskaydiaCove Nerd Font Mono"
  "Hack Nerd Font Mono"
  "FantasqueSansM Nerd Font Mono"
)

die() { printf 'fonts.sh: %s\n' "$*" >&2; exit 1; }

ensure_config_dir() {
  [ -d "$CONFIG_DIR" ] || die "kitty config directory not found: $CONFIG_DIR"
}

ensure_fonts_conf() {
  ensure_config_dir
  if [ ! -f "$FONTS_CONF" ]; then
    cat > "$FONTS_CONF" <<'EOF'
# Managed by ~/.config/nvim/scripts/fonts.sh
# Change fonts with :Font inside Neovim, or:
#   bash ~/.config/nvim/scripts/fonts.sh set "FiraCode Nerd Font Mono"
EOF
    printf 'Created %s\n' "$FONTS_CONF"
  fi
}

has_include() {
  [ -f "$KITTY_CONF" ] && grep -Eq '^[[:space:]]*include[[:space:]]+(\./)?fonts\.conf[[:space:]]*$' "$KITTY_CONF"
}

install_include() {
  ensure_fonts_conf
  if has_include; then
    printf 'kitty.conf already includes fonts.conf\n'
    return 0
  fi
  if [ ! -f "$KITTY_CONF" ]; then
    die "kitty.conf not found: $KITTY_CONF"
  fi
  cp -a -- "$KITTY_CONF" "$KITTY_CONF.pre-minimal-$STAMP"
  # shellcheck disable=SC2094
  {
    printf '\n# Managed by ~/.config/nvim/scripts/fonts.sh (backup: %s)\n' "$(basename "$KITTY_CONF").pre-minimal-$STAMP"
    printf 'include ./fonts.conf\n'
  } >> "$KITTY_CONF"
  printf 'Added include to %s (backup: %s)\n' "$KITTY_CONF" "$KITTY_CONF.pre-minimal-$STAMP"
}

font_installed() {
  local family="$1" out
  out="$(fc-match -f '%{family}\n' "$family" 2>/dev/null | head -n1 | tr '[:upper:]' '[:lower:]')"
  case "$out" in
    *"$(printf '%s' "$family" | tr '[:upper:]' '[:lower:]')"*) return 0 ;;
    *) return 1 ;;
  esac
}

set_font() {
  local family="$1"
  local found=0
  for f in "${FONTS[@]}"; do
    [ "$f" = "$family" ] && found=1
  done
  [ "$found" -eq 1 ] || die "not one of the managed fonts: $family"
  font_installed "$family" || die "font not installed: $family (run: make packages && fc-cache -f)"
  ensure_fonts_conf
  install_include >/dev/null
  cat > "$FONTS_CONF" <<EOF
# Managed by ~/.config/nvim/scripts/fonts.sh
font_family $family
font_size $FONT_SIZE
EOF
  if [ "$NO_RELOAD" = "1" ]; then
    printf 'Font set to %s (reload skipped by FONTS_NO_RELOAD=1)\n' "$family"
  elif pgrep -x kitty >/dev/null 2>&1; then
    # kitty reloads its config on SIGUSR1 (same mechanism as its internal helper).
    pkill -USR1 -x kitty 2>/dev/null || true
    printf 'Font set to %s (kitty reloaded)\n' "$family"
  else
    printf 'Font set to %s (start kitty to apply)\n' "$family"
  fi
}

case "${1:-list}" in
  install)
    install_include
    ;;
  list)
    for f in "${FONTS[@]}"; do
      if font_installed "$f"; then printf '%-34s installed\n' "$f"; else printf '%-34s MISSING\n' "$f"; fi
    done
    ;;
  current)
    if [ -f "$FONTS_CONF" ] && grep -q '^font_family' "$FONTS_CONF"; then
      grep '^font_family' "$FONTS_CONF" | sed 's/^font_family[[:space:]]*//'
    else
      printf 'kitty.conf default\n'
    fi
    ;;
  set)
    [ $# -ge 2 ] || die 'usage: fonts.sh set "Font Family"'
    set_font "$2"
    ;;
  *)
    die 'usage: fonts.sh [install|list|current|set "Font Family"]'
    ;;
esac
