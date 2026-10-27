#!/bin/bash

set -eu

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

run0 bash -c "apt update && apt upgrade"

echo ""
echo "Updating manually installed debian packages..."
"$SCRIPT_DIR"/update-extra-package-ghostty.sh
"$SCRIPT_DIR"/update-extra-package-neovim.sh
