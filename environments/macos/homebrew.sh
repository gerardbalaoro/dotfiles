#!/usr/bin/env bash
set -euo pipefail

# mise declares Homebrew packages but does not install Homebrew itself.
if [[ ! -x /opt/homebrew/bin/brew && ! -x /usr/local/bin/brew ]] && ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
