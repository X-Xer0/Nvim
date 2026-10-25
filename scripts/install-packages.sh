#!/usr/bin/env bash
# Install everything this config needs from the official Arch repositories.
# No AUR, no Mason, no compilers-from-source.
set -euo pipefail

if ! command -v pacman >/dev/null 2>&1; then
  echo "This config targets Arch Linux (pacman not found)." >&2
  exit 1
fi

PACKAGES=(
  # Runtime / editor dependencies
  git curl unzip tar make gcc clang nodejs npm python
  tree-sitter-cli ripgrep fd fzf wl-clipboard

  # Image/PDF preview conversion
  imagemagick poppler

  # Language servers
  clang
  lua-language-server
  pyright
  ruff
  typescript typescript-language-server
  vscode-html-languageserver
  vscode-css-languageserver
  vscode-json-languageserver
  marksman
  yaml-language-server
  bash-language-server shellcheck
  taplo-cli

  # Formatters
  prettier stylua shfmt

  # Five coding fonts (JetBrains Mono and Fantasque are already installed)
  ttf-firacode-nerd
  ttf-cascadia-code-nerd
  ttf-hack-nerd
)

echo "Packages to install:"
printf '  %s\n' "${PACKAGES[@]}"
echo
echo "Running: sudo pacman -S --needed ..."
sudo pacman -S --needed "${PACKAGES[@]}"

# Make the new font families visible immediately.
fc-cache -f >/dev/null 2>&1 || true

echo
echo "Done. Verify with: make doctor"
echo "Then run: make test"
