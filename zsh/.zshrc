export GPG_TTY=$(tty)
export ZSH="$HOME/.oh-my-zsh"

# ZSH_THEME="mrtazz" # set by `omz`

fpath+=(/opt/homebrew/share/zsh/site-functions)  # brew-installed prompt themes (typewritten)
autoload -U promptinit; promptinit
prompt typewritten

plugins=(
  git
  zsh-syntax-highlighting
  tmux
  npm
  dotenv
  fzf
  docker
)

# tmux plugin (must be set before oh-my-zsh.sh is sourced)
ZSH_TMUX_AUTOSTART=true                  # start tmux automatically on shell launch
ZSH_TMUX_AUTOCONNECT=true                # attach to an existing session instead of creating a new one
ZSH_TMUX_DEFAULT_SESSION_NAME="main"     # session to attach to / create
ZSH_TMUX_AUTOQUIT=false                  # keep terminal open after detaching/exiting tmux

# skip dotenv prompt to load .env
ZSH_DOTENV_PROMPT=false

# oh-my-zsh must load BEFORE our aliases, otherwise its plugins (e.g. git: gl='git pull')
# overwrite them
source $ZSH/oh-my-zsh.sh

# aliases
alias vi='nvim'
alias lg='lazygit'
alias ld='lazydocker'

alias push='git push origin'
alias pull='git pull'

alias ctx='kubectx'
alias ctl='kubectl'

alias rm='trash' # use trash instead of rm

alias c='copilot --allow-all-tools --allow-all-paths'

## git
alias gco="git checkout"
alias gcb="git checkout -b"
alias gs="git status"
alias gl='git log --pretty=format:"%C(yellow)%h %C(blue)%ad %C(green)%an %C(auto)%d %C(reset)- %s" --date=short'
alias gld="git log --stat --pretty=format:'%C(yellow)%h %C(blue)%ad %C(green)%an %C(auto)%d %C(reset)- %s' --date=short"
alias gra='git log --graph --all --pretty=format:"%C(yellow)%h %C(blue)%ad %C(green)%an %C(auto)%d %C(reset)- %s" --date=short'

## eza - https://eza.rocks/
alias l='eza -laTh --level=1 --git --icons'

# zoxide
eval "$(zoxide init zsh)"

# nvim
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

export PATH="$HOME/.local/bin:$PATH"

# export the config home
export XDG_CONFIG_HOME="$HOME/.config"

# ghostty CLI (the brew cask only installs the .app; the binary lives inside the bundle)
export PATH="$PATH:/Applications/Ghostty.app/Contents/MacOS"

# use config file for k9s
export K9S_CONFIG_DIR=~/.config/k9s

# default password for psql
export PGPASSWORD='postgres'

# changing docker sock, specially because of grype
export DOCKER_HOST=unix://$HOME/.colima/default/docker.sock
