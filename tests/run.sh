#!/usr/bin/env bash
# Headless acceptance test runner. Uses a fresh state/cache dir so tests never
# touch your undo history, shada, sessions, or theme choice.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="${TMPDIR:-/tmp}/nvim-minimal-test"
export XDG_STATE_HOME="$TEST_ROOT/state"
export XDG_CACHE_HOME="$TEST_ROOT/cache"
rm -rf -- "$TEST_ROOT"
mkdir -p -- "$XDG_STATE_HOME" "$XDG_CACHE_HOME"

cd "$ROOT"

echo "== ensuring plugins =="
nvim --headless +'qa!' >/dev/null

echo "== running spec =="
nvim --headless -c "luafile $ROOT/tests/spec.lua"

echo "== font switcher sandbox =="
FONT_LIST="$(bash "$ROOT/scripts/fonts.sh" list 2>/dev/null || true)"
if grep -q 'FiraCode Nerd Font Mono *installed' <<< "$FONT_LIST"; then
  FONT_ROOT="$(mktemp -d)"
  mkdir -p "$FONT_ROOT/kitty"
  : > "$FONT_ROOT/kitty/kitty.conf"
  XDG_CONFIG_HOME="$FONT_ROOT" FONTS_NO_RELOAD=1 bash "$ROOT/scripts/fonts.sh" install >/dev/null
  XDG_CONFIG_HOME="$FONT_ROOT" FONTS_NO_RELOAD=1 bash "$ROOT/scripts/fonts.sh" set "FiraCode Nerd Font Mono" >/dev/null
  XDG_CONFIG_HOME="$FONT_ROOT" bash "$ROOT/scripts/kitty.sh" install >/dev/null
  grep -qx 'font_family FiraCode Nerd Font Mono' "$FONT_ROOT/kitty/fonts.conf"
  grep -qx 'include ./fonts.conf' "$FONT_ROOT/kitty/kitty.conf"
  grep -qx 'include ./ide-keys.conf' "$FONT_ROOT/kitty/kitty.conf"
  grep -q '^map ctrl+shift+e send_text all' "$FONT_ROOT/kitty/ide-keys.conf"
  rm -rf -- "$FONT_ROOT"
  echo "font switcher OK"
else
  echo "font switcher SKIPPED (install fonts with: make packages)"
fi
