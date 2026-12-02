#!/bin/bash

set -eu

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

echo "Updating firmware..."
fwupdmgr refresh --force && fwupdmgr get-updates && fwupdmgr update

echo ""
echo "Updating system packages..."
"$SCRIPT_DIR"/update-system-packages.sh

if command -v cargo &>/dev/null; then
  echo ""
  echo "Updating manually installed cargo packages..."
  cargo-install-update install-update --all
fi

if command -v brew &>/dev/null; then
  echo ""
  echo "Updating brew packages..."
  brew update || (rm -rf "$(brew --cache)" && brew update)
  brew upgrade
fi

if command -v snap &>/dev/null; then
  echo ""
  echo "Updating snaps..."
  run0 snap refresh
fi

if command -v mise &>/dev/null; then
  echo ""
  echo "Updating mise tools..."
  mise upgrade
fi

if command -v uv &>/dev/null; then
  echo ""
  echo "Updating uv tools..."
  uv tool upgrade --all
fi

if command -v nvim &>/dev/null; then
  echo ""
  echo "Updating LazyVim plugins..."
  nvim --headless -c 'Lazy! sync' -c Mason -c MasonUpdate -c 'echo ""' -c 'autocmd User MasonUpdateAllComplete quitall' -c MasonUpdateAll
fi
