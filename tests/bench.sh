#!/usr/bin/env bash
# Startup benchmark. Reports median headless and TUI startup, plugin count.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="${TMPDIR:-/tmp}/nvim-minimal-bench"
export XDG_STATE_HOME="$TEST_ROOT/state"
export XDG_CACHE_HOME="$TEST_ROOT/cache"
mkdir -p -- "$XDG_STATE_HOME" "$XDG_CACHE_HOME"
cd "$ROOT"

median() {
  sort -n | awk '{a[NR]=$1} END {if (NR==0) exit 1; if (NR%2) print a[(NR+1)/2]; else print (a[NR/2]+a[NR/2+1])/2}'
}

headless=()
for i in 1 2 3 4 5; do
  log="/tmp/nvim-bench-h-$i.log"
  rm -f "$log"
  nvim --headless --startuptime "$log" +'qa!' >/dev/null 2>&1
  ms=$(grep 'NVIM STARTED' "$log" | tail -1 | awk '{print $1}')
  headless+=("$ms")
done

tui=()
for i in 1 2 3; do
  log="/tmp/nvim-bench-t-$i.log"
  rm -f "$log"
  TERM=xterm-kitty script -qec "nvim --startuptime '$log' +qa" /dev/null >/dev/null 2>&1 || true
  ms=$(grep 'NVIM STARTED' "$log" | tail -1 | awk '{print $1}')
  tui+=("$ms")
done

hmed=$(printf '%s\n' "${headless[@]}" | median)
tmed=$(printf '%s\n' "${tui[@]}" | median)
plugins=$(nvim --headless +'lua io.write(#vim.pack.get())' +'qa!' 2>/dev/null | tr -dc '0-9')

echo "headless startup (ms): ${headless[*]}  median=$hmed"
echo "TUI startup      (ms): ${tui[*]}  median=$tmed"
echo "managed plugins      : $plugins"
echo
echo "Targets: headless < 200ms, TUI < 400ms on this machine (loaded CPU skews results)."
