#!/usr/bin/env bash
# Sets up a fresh Mac. Safe to re-run: every step skips what is already done.
set -euo pipefail
cd "$(dirname "$0")"

TOOLS=(fish git iterm2)
BREW=/opt/homebrew/bin/brew

install_homebrew() {
  [[ -x "$BREW" ]] || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # The installer does not touch PATH of the running shell
  eval "$("$BREW" shellenv)"
}

# A single failing package must not stop the tool setup below; re-run install.sh to retry.
install_packages() {
  brew bundle || echo "WARNING: brew bundle had failures, see output above. Re-run install.sh to retry." >&2
}

# For each tool in home/: symlink its files into ~, then run its setup.sh if present.
# --no-folding: link files only, never whole directories like ~/.config
# --ignore:     setup.sh at the package root is run, not linked
setup_tools() {
  for tool in "${TOOLS[@]}"; do
    echo "==> $tool"
    stow --no-folding --ignore='^setup\.sh' -d home -t ~ "$tool"
    if [[ -f "home/$tool/setup.sh" ]]; then
      bash "home/$tool/setup.sh"
    fi
  done
}

main() {
  install_homebrew
  install_packages
  setup_tools
  echo "Done. Open a new terminal, then run: tide configure"
}

main
