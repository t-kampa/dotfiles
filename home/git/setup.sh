#!/usr/bin/env bash
# Creates ~/.gitconfig.local with the machine's git identity (git-ignored, included by .gitconfig).
# Safe to re-run.
set -euo pipefail

LOCAL="$HOME/.gitconfig.local"

[[ -f "$LOCAL" ]] && exit 0

ask() {
  local value=""
  while [[ -z "$value" ]]; do read -rp "$1: " value || exit 1; done
  printf '%s' "$value"
}

name="$(ask "Git name")"
email="$(ask "Git email")"
git config --file "$LOCAL" user.name "$name"
git config --file "$LOCAL" user.email "$email"
