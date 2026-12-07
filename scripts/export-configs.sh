#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Export selected user configurations

set -euo pipefail

umask 077

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
HOST="$(hostname -s)"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

WORKDIR="$(mktemp -d)"
DEST="$WORKDIR/configs"

OUTPUT="$HOME/graphite-configs-${HOST}-${TIMESTAMP}.tar.gz"

trap 'rm -rf -- "$WORKDIR"' EXIT

mkdir -p "$DEST"

copy_config() {
    local source="$1"
    local target="$2"

    if [[ -f "$source" && ! -L "$source" ]]; then
        mkdir -p "$(dirname "$DEST/$target")"

        cp -- "$source" "$DEST/$target"

        printf '[ OK ] %s\n' "$target"
    else
        printf '[SKIP] %s\n' "$source"
    fi
}

echo "========== MICRO =========="

copy_config "$CONFIG_HOME/micro/settings.json" \
    "micro/settings.json"

copy_config "$CONFIG_HOME/micro/bindings.json" \
    "micro/bindings.json"

if [[ -d "$CONFIG_HOME/micro/colorschemes" ]]; then
    while IFS= read -r -d '' file; do
        copy_config "$file" \
            "micro/colorschemes/$(basename "$file")"
    done < <(
        find "$CONFIG_HOME/micro/colorschemes" \
            -maxdepth 1 -type f \
            -name '*graphite*.micro' -print0
    )
fi

echo
echo "========== VIM =========="

copy_config "$HOME/.vimrc" "vim/vimrc"

if [[ -d "$HOME/.vim/colors" ]]; then
    while IFS= read -r -d '' file; do
        copy_config "$file" \
            "vim/colors/$(basename "$file")"
    done < <(
        find "$HOME/.vim/colors" \
            -maxdepth 1 -type f \
            -iname '*graphite*.vim' -print0
    )
fi

echo
echo "========== ZSH =========="

copy_config "$HOME/.zshrc" "zsh/zshrc"

if [[ -d "$CONFIG_HOME/zsh" ]]; then
    while IFS= read -r -d '' file; do
        copy_config "$file" \
            "zsh/$(basename "$file")"
    done < <(
        find "$CONFIG_HOME/zsh" \
            -maxdepth 1 -type f \
            -name '*.zsh' \
            ! -name '*.local.zsh' \
            -print0
    )
fi

echo
echo "========== STARSHIP =========="

copy_config "$CONFIG_HOME/starship.toml" \
    "starship/starship.toml"

echo
echo "========== KITTY =========="

if [[ -d "$CONFIG_HOME/kitty" ]]; then
    while IFS= read -r -d '' file; do
        relative="${file#"$CONFIG_HOME/kitty/"}"

        copy_config "$file" "kitty/$relative"
    done < <(
        find "$CONFIG_HOME/kitty" \
            -type f -name '*.conf' -print0
    )
fi

echo
echo "========== FASTFETCH =========="

copy_config "$CONFIG_HOME/fastfetch/config.jsonc" \
    "fastfetch/config.jsonc"

echo
echo "========== BAT =========="

copy_config "$CONFIG_HOME/bat/config" \
    "bat/config"

echo
echo "========== ARCHIVE =========="

tar -czf "$OUTPUT" -C "$WORKDIR" configs

tar -tzf "$OUTPUT"

echo
printf 'Archive created: %s\n' "$OUTPUT"
