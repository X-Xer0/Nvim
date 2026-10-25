#!/usr/bin/env bash
# Health report: required binaries + Neovim config report + fonts.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
STRICT=0
[ "${1:-}" = "--strict" ] && STRICT=1
missing=0

check() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    printf '  %-34s %s\n' "$name" "$(command -v "$name")"
  else
    printf '  %-34s MISSING\n' "$name"
    missing=$((missing + 1))
  fi
}

echo "== binaries =="
for b in nvim git curl unzip tar make gcc clang clangd clang-format \
  node npm python3 tree-sitter rg fd fzf magick identify pdftoppm \
  lua-language-server pyright-langserver ruff \
  typescript-language-server prettier stylua shfmt \
  vscode-html-language-server vscode-css-language-server vscode-json-language-server \
  marksman yaml-language-server bash-language-server shellcheck taplo; do
  check "$b"
done

echo
echo "== Neovim report =="
TEST_ROOT="${TMPDIR:-/tmp}/nvim-minimal-doctor"
mkdir -p "$TEST_ROOT/state" "$TEST_ROOT/cache"
XDG_STATE_HOME="$TEST_ROOT/state" XDG_CACHE_HOME="$TEST_ROOT/cache" \
  nvim --headless \
  +'lua for _, l in ipairs(require("features.doctor").report()) do print(l) end' \
  +'qa!' 2>&1 | sed 's/^/  /'

echo
echo "== fonts =="
bash scripts/fonts.sh list | sed 's/^/  /'

echo
if [ "$missing" -gt 0 ]; then
  echo "$missing required binary/binaries missing."
  echo "Run: make packages"
  [ "$STRICT" -eq 1 ] && exit 1
  exit 0
fi
echo "All required binaries are present."
