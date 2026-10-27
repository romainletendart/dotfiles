#!/bin/bash

set -eu

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

echo "Updating firmware..."
sudo -- fwupdmgr refresh --force && fwupdmgr update

echo ""
echo "Updating system packages..."
"$SCRIPT_DIR"/update-system-packages.sh

echo ""
echo "Updating manually installed cargo packages..."
cargo-install-update install-update --all

echo ""
echo "Updating brew packages..."
brew update || (rm -rf "$(brew --cache)" && brew update)
brew upgrade

echo ""
echo "Updating snaps..."
sudo snap refresh

echo ""
echo "Updating mise tools..."
mise upgrade

echo ""
echo "Updating uv tools..."
uv tool upgrade --all
