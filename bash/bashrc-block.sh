# >>> ubuntu-setup >>>

alias ..='cd ..'
alias ...='cd ../..'

# Copy stdin or a file to the terminal clipboard using OSC 52.
# Writes to /dev/tty so it also works inside pipelines.
# Usage: cat file | osc52   or   osc52 file
osc52() {
    local encoded
    encoded=$(base64 -w 0 < "${1:-/dev/stdin}") || return
    printf '\033]52;c;%s\a' "$encoded" > /dev/tty
}

command -v batcat >/dev/null 2>&1 && alias bat='batcat'
command -v fdfind >/dev/null 2>&1 && alias fd='fdfind'

alias anydesk="GDK_BACKEND=x11 anydesk"

# fzf: search hidden files with fd, preview with bat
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

[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# lincheney's TAB completion; installed by ubuntu-setup-script's fzf block.
# Sourced after ~/.fzf.bash on purpose: its TAB binding is the one we want,
# junegunn's installer is run with --no-completion so only CTRL-T/ALT-C come from it.
if [ -f "$HOME/.local/bin/fzf-bash-completion.sh" ]; then
    source "$HOME/.local/bin/fzf-bash-completion.sh"
    bind -x '"\t": fzf_bash_completion'
fi

command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"

# required by GPG/pinentry for terminal prompts (GCM, pass)
export GPG_TTY
GPG_TTY=$(tty)

# uv installer env
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# nvm (Node version manager), installed by ubuntu-setup-script via git.
# Sourcing nvm.sh adds ~100ms to shell startup; it prepends the active version's bin itself.
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# opencode (installed by ubuntu-setup-script; kept here so it survives a fresh ~/.bashrc)
[ -d "$HOME/.opencode/bin" ] && export PATH="$HOME/.opencode/bin:$PATH"

# /usr/lib/wsl/lib only exists on WSL (GPU drivers, etc.)
[ -d /usr/lib/wsl/lib ] && export PATH="/usr/lib/wsl/lib:$PATH"
export PATH="$HOME/.fzf/bin:$HOME/bin:$HOME/.local/bin:$PATH"

# Secrets (API tokens etc.) must live outside this tracked file.
[ -f "$HOME/.bash_secrets" ] && . "$HOME/.bash_secrets"

# <<< ubuntu-setup <<<
