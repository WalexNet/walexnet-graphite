export PATH="$HOME/.local/bin:$PATH"
export EDITOR=micro VISUAL=micro
HISTFILE=$HOME/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS SHARE_HISTORY
autoload -Uz compinit
compinit
bindkey -v
bindkey -M viins '^[[3~' delete-char
bindkey -M viins '^[[H' beginning-of-line
bindkey -M viins '^[[F' end-of-line
bindkey -M viins '^[[1~' beginning-of-line
bindkey -M viins '^[[4~' end-of-line
bindkey -M viins '^[[2~' overwrite-mode
alias ls='eza --group-directories-first'
alias l='eza -lah --group-directories-first'
alias ll='eza -lh --group-directories-first'
alias la='eza -la --group-directories-first'
alias lt='eza --tree'
alias ..='cd ..'
alias ...='cd ../..'
alias catb='bat'
alias catbp='bat -p'
alias grep='grep --color=auto'
command -v fdfind >/dev/null && alias fd=fdfind
export FZF_DEFAULT_OPTS='--height=45% --layout=reverse --border'
if command -v batcat >/dev/null; then export FZF_CTRL_T_OPTS="--preview 'batcat --color=always --style=numbers {} 2>/dev/null'"; fi
[[ ! -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] || source /usr/share/doc/fzf/examples/key-bindings.zsh
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
[[ ! -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] || source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
export STARSHIP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml"
eval "$(starship init zsh)"
[[ ! -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] || source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

TRANSIENT_PROMPT_TRANSIENT_PROMPT='%F{#45c4b0}❯%f '
[[ ! -r ${XDG_CONFIG_HOME:-$HOME/.config}/zsh/zsh-transient-prompt/transient-prompt.zsh-theme ]] || source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/zsh-transient-prompt/transient-prompt.zsh-theme"
