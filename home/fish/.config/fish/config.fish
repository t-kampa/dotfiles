# Environment and tool init.
# Aliases and functions live in conf.d/ (loaded before this file, must not call binaries at load time).

set fish_greeting ""

# Homebrew
/opt/homebrew/bin/brew shellenv fish | source

# bun global packages
set --export BUN_INSTALL "$HOME/.bun"
fish_add_path --path $BUN_INSTALL/bin

# User-local binaries (e.g. Claude Code native installer)
fish_add_path --path --append $HOME/.local/bin

# zoxide (provides z / zi)
if status --is-interactive; and type -q zoxide
    zoxide init fish | source
end
