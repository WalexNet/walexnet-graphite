# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite
# Editor y paginador
if (( $+commands[micro] )); then
    export EDITOR=micro MICRO_TRUECOLOR=1
elif (( $+commands[vim] )); then
    export EDITOR=vim
else
    export EDITOR=vi
fi
export VISUAL="$EDITOR"
export PAGER="${PAGER:-less}"
export STARSHIP_CONFIG="${STARSHIP_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml}"

# Herramientas personales
typeset -U path
path=("$HOME/.local/bin" $path)

# Historial Zsh
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
setopt SHARE_HISTORY

# Navegación
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# Colores personalizados
if [[ -f "$HOME/.dir_colors" ]] && (( $+commands[dircolors] )); then
    eval "$(dircolors -b "$HOME/.dir_colors")"
fi
