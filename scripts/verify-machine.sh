#!/usr/bin/env bash
# Verify that the Neovim setup did not alter unrelated user/system config.
# Compares against scripts/snapshot-machine.sh output.
set -uo pipefail

BASELINE="${HOME}/.local/state/nvim-minimal-baseline"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
fail=0

if [ ! -f "$BASELINE/files.sha256" ]; then
  echo "No baseline found. Run: make snapshot" >&2
  exit 2
fi

echo "== file hashes =="
if sha256sum -c --quiet "$BASELINE/files.sha256"; then
  echo "  All tracked files unchanged."
else
  echo "  One or more tracked files changed (see above)."
  fail=1
fi

echo
echo "== package list =="
pacman -Qq | sort > /tmp/nvim-minimal-packages-now.txt
removed="$(comm -23 "$BASELINE/packages.txt" /tmp/nvim-minimal-packages-now.txt)"
added="$(comm -13 "$BASELINE/packages.txt" /tmp/nvim-minimal-packages-now.txt)"
if [ -n "$removed" ]; then
  echo "  Packages removed since baseline:"
  printf '%s\n' "$removed" | sed 's/^/    /'
  fail=1
else
  echo "  No packages removed."
fi
if [ -n "$added" ]; then
  echo "  Packages added since baseline (expected if you ran make packages):"
  printf '%s\n' "$added" | sed 's/^/    /'
else
  echo "  No packages added."
fi

echo
echo "== unrelated tools still work =="
for spec in \
  "nvim --clean --headless -i NONE +qa|nvim --clean" \
  "vim -es -i NONE +q|vim -es" \
  "zsh -i -c exit|zsh -i"; do
  cmd="${spec%|*}"; label="${spec#*|}"
  if eval "$cmd" >/dev/null 2>&1; then
    echo "  $label: ok"
  else
    echo "  $label: FAILED"
    fail=1
  fi
done

echo
echo "== editor/env =="
printf '  nvim: %s\n' "$(command -v nvim)"
printf '  vim:  %s\n' "$(command -v vim)"
printf '  EDITOR: %s\n' "${EDITOR:-<unset>}"

echo
if [ "$fail" -eq 0 ]; then
  echo "Machine integrity: OK"
else
  echo "Machine integrity: FAILED"
fi
exit "$fail"
