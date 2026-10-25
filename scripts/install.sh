#!/usr/bin/env bash
# One-time/upgrade install: ensure plugins, parsers, fonts include, tests.
# Safe to re-run. Does not run sudo.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

command -v nvim >/dev/null 2>&1 || { echo "nvim not found" >&2; exit 1; }
nvim --headless +'lua assert(vim.fn.has("nvim-0.12") == 1, "Neovim 0.12 required")' +'qa!' \
  || { echo "Neovim 0.12+ is required." >&2; exit 1; }

echo "== kitty includes =="
bash scripts/fonts.sh install
bash scripts/kitty.sh install

echo "== plugins =="
# First startup installs every feature plugin; ensure_all installs the four
# non-selected theme plugins too.
nvim --headless \
  +'lua require("features.themes").ensure_all()' \
  +'qa!'

echo "== treesitter parsers =="
nvim --headless \
  +'lua local ok, err = require("features.treesitter").install(); if not ok then error(err) end' \
  +'qa!'

echo "== tests =="
bash tests/run.sh

echo
echo "Config installed at $ROOT"
echo "Next: make packages   (one sudo command; installs language servers/fonts)"
echo "Then: make doctor && make test && make bench"
