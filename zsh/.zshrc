# Return if not interactive
[[ -o interactive ]] || return

# -----------------------------
# History
# -----------------------------
HISTFILE="$HOME/.histfile"
HISTSIZE=10000
# matches HISTFILESIZE in bash
SAVEHIST=20000

setopt HIST_IGNORE_ALL_DUPS
setopt SHARE_HISTORY
setopt INTERACTIVE_COMMENTS
# record timestamps, matching HISTTIMEFORMAT in bash
setopt EXTENDED_HISTORY

# -----------------------------
# Environment
# -----------------------------
typeset -U path fpath

path=(
  "$HOME/.local/bin"
  "$HOME/bin"
  "$HOME/.fzf/bin"
  "$HOME/.opencode/bin"
  $path
)

export PATH

# /usr/lib/wsl/lib only exists on WSL (GPU drivers, etc.)
[ -d /usr/lib/wsl/lib ] && path=(/usr/lib/wsl/lib $path)

# -----------------------------
# Aliases
# -----------------------------
# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

alias ll='ls -lahF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
command -v batcat >/dev/null 2>&1 && alias bat='batcat'
command -v fdfind >/dev/null 2>&1 && alias fd='fdfind'

alias anydesk="GDK_BACKEND=x11 anydesk"

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# -----------------------------
# FZF
# -----------------------------
export FZF_DEFAULT_COMMAND='fdfind --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fdfind --type d --hidden --follow --exclude .git'

export FZF_DEFAULT_OPTS="
  --height 50%
  --layout=reverse
  --border
  --inline-info
  --cycle
  --bind='ctrl-d:preview-half-page-down,ctrl-u:preview-half-page-up,ctrl-e:preview-bottom,ctrl-y:preview-top'
"

# Use bat for preview if available
export FZF_CTRL_T_OPTS="
  --preview 'batcat --style=numbers --color=always --line-range :500 {} 2>/dev/null || cat {}'
  --preview-window=right:60%:wrap
"

export FZF_ALT_C_OPTS="
  --preview 'tree -C {} | head -200'
"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# -----------------------------
# uv
# -----------------------------
# uv installer env
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# -----------------------------
# nvm (Node version manager)
# -----------------------------
# nvm (Node version manager), installed by the README's NodeJS section via git.
# Sourcing nvm.sh adds ~100ms to shell startup; it prepends the active version's bin itself.
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# -----------------------------
# Plugin directory
# -----------------------------
ZSH_PLUGIN_DIR="$HOME/.config/zsh"

# -----------------------------
# Completion
# -----------------------------
if [[ -d "$ZSH_PLUGIN_DIR/zsh-completions/src" ]]; then
  fpath=("$ZSH_PLUGIN_DIR/zsh-completions/src" $fpath)
fi

autoload -Uz compinit

zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"

zmodload zsh/stat 2>/dev/null
zmodload zsh/datetime 2>/dev/null

if [[ ! -s "$zcompdump" ]]; then
  compinit -d "$zcompdump"
elif (( EPOCHSECONDS - $(zstat +mtime "$zcompdump" 2>/dev/null || echo 0) > 86400 )); then
  compinit -d "$zcompdump"
else
  compinit -C -d "$zcompdump"
fi

if [ -f "$ZSH_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh" ]; then
    source "$ZSH_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh"
fi

# -----------------------------
# Starship prompt
# -----------------------------
# If uses zsh-vi-mode
# if [[ "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select" || \
#      "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select-wrapped" ]]; then
#      zle -N zle-keymap-select "";
# fi

command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# -----------------------------
# zsh-vi-mode
# -----------------------------
# ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
# ZVM_VI_VISUAL_ESCAPE_BINDKEY=jk

# [ -f "$ZSH_PLUGIN_DIR/zsh-vi-mode/zsh-vi-mode.plugin.zsh" ] && \
#   source "$ZSH_PLUGIN_DIR/zsh-vi-mode/zsh-vi-mode.plugin.zsh"

# -----------------------------
# zsh-autosuggestions
# -----------------------------
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE="20"
ZSH_AUTOSUGGEST_USE_ASYNC=1

[ -f "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && \
  source "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"

# -----------------------------
# zsh-syntax-highlighting
# Must be last
# -----------------------------
[ -f "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && \
  source "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# Copy stdin or a file to the terminal clipboard using OSC 52.
# Writes to /dev/tty so it also works inside pipelines.
# Usage: cat file | osc52   or   osc52 file
osc52() {
    local encoded
    encoded=$(base64 -w 0 < "${1:-/dev/stdin}") || return
    printf '\033]52;c;%s\a' "$encoded" > /dev/tty
}

export GPG_TTY=$(tty)

# Secrets (API tokens etc.) must live outside this tracked file.
# ~/.config/zsh is created by the README's ZSH section and is not in the repo.
[ -f "$HOME/.config/zsh/secrets.zsh" ] && source "$HOME/.config/zsh/secrets.zsh"
