#!/usr/bin/env bash
# Makes fish the login shell, installs the plugins from fish_plugins and Node LTS.
# Safe to re-run.
set -euo pipefail

FISH=/opt/homebrew/bin/fish

# chsh only accepts shells listed in /etc/shells
grep -qxF "$FISH" /etc/shells || echo "$FISH" | sudo tee -a /etc/shells >/dev/null
[[ "$(dscl . -read "/Users/$USER" UserShell | awk '{print $2}')" == "$FISH" ]] || chsh -s "$FISH"

"$FISH" -c '
  type -q fisher
  or curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
  fisher update
'

# Node via nvm.fish: install current LTS, pin the concrete version as default.
# An alias like "lts" as default would break shell startup once the index moves to a version not installed.
# Skipped if a default is already pinned, so a re-run never silently switches Node versions.
"$FISH" -c '
  set -q nvm_default_version; and exit 0
  nvm install lts
  set --universal nvm_default_version (nvm current)
'
