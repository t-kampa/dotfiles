# ---- LS (lsd) ----

alias ls='lsd'
alias l='ls -l'
alias la='ls -a'
alias ll='ls -lh'
alias lla='ls -lha'
alias lt='ls --tree'

# ---- BREW ----

alias brewup='brew update && brew upgrade --greedy'
alias brewuprune='brewup && brew cleanup --prune=all'
alias brewin='brew install'
alias brewinc='brew install --cask'

# ---- iCLOUD ----

alias cdi='cd "$HOME/Library/Mobile Documents/com~apple~CloudDocs"'
alias cdo='cd "$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents"'

# ---- DOCK ----

alias add-dock-space='defaults write com.apple.dock persistent-apps -array-add \'{"tile-type"="spacer-tile";}\'; killall Dock'
alias add-dock-small-space='defaults write com.apple.dock persistent-apps -array-add \'{"tile-type"="small-spacer-tile";}\'; killall Dock'
