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
