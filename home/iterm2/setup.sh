#!/usr/bin/env bash
# Points iTerm2 to the linked settings folder, so it loads com.googlecode.iterm2.plist from there.
# Save mode stays "Manual" (iTerm default): changes reach the repo only via Settings > General > Settings > "Save Now".
# Safe to re-run. Takes effect on the next iTerm2 start.
set -euo pipefail

defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$HOME/.config/iterm2"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
