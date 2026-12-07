# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite
if (( $+commands[eza] )); then
# Listados habituales
alias ls='eza --icons=auto --group-directories-first'
alias l='eza -lahb --icons=auto --group-directories-first'
alias ll='eza -lhb --icons=auto --group-directories-first'
alias la='eza -labh --icons=auto --group-directories-first'

# Visualización en árbol
alias lt='eza --tree --icons=auto'
alias lt2='eza --tree --level=2 --icons=auto'
alias lt3='eza --tree --level=3 --icons=auto'

# Listados especializados
alias ldir='eza -D --icons=auto'
alias lf='eza -f --icons=auto'
alias lfile='eza -f --icons=auto'
alias lsize='eza -lh --icons=auto --sort=size --reverse'
alias ldate='eza -lh --icons=auto --sort=modified --reverse'
alias lg='eza -lah --icons=auto --git --group-directories-first'
alias lp='eza -lh --icons=auto --octal-permissions'

# Árbol de proyectos
alias lproject='eza --tree --level=3 --icons=auto --git-ignore --ignore-glob="__pycache__|node_modules|venv|.venv|.git"'

else
    alias ls='ls --color=auto --group-directories-first'
    alias l='ls -lah'
    alias ll='ls -lh'
    alias la='ls -la'
    ldir() { find "${1:-.}" -mindepth 1 -maxdepth 1 -type d; }
    lfile() { find "${1:-.}" -mindepth 1 -maxdepth 1 -type f; }
    alias lf=lfile
    if (( $+commands[tree] )); then
        alias lt=tree
        alias lt2='tree -L 2'
        alias lt3='tree -L 3'
    fi
fi
if (( $+commands[bat] )); then
    alias catb=bat catbp='bat -p'
elif (( $+commands[batcat] )); then
    alias catb=batcat catbp='batcat -p'
else
    alias catb=cat catbp=cat
fi
alias ..='cd ..' ...='cd ../..' ....='cd ../../..'
# Búsqueda
alias grep='grep --color=auto'

# Espacio en disco
alias dfh='df -h'
alias duh='du -sh'

# Git
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -15'

# Docker
alias dps='docker ps'
alias dpa='docker ps -a'
alias di='docker images'
alias dc='docker compose'

# Historial
alias hist='history 1'


# ==========================================
# INFORMACION DEL SISTEMA
# ==========================================

alias sysinfo='hostnamectl'
alias disks='lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS'
alias interfaces='ip -br addr'
alias failed='systemctl --failed'


# WalexNET Graphite - Adaptive Fastfetch
if (( $+commands[fastfetch] )); then
    alias fastfetch='graphite_fetch'
fi
