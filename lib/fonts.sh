#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only font discovery. No downloads or changes to HOME.
fonts_plan() {
    local inventory family chosen='' preferred='JetBrainsMono Nerd Font Mono'
    if ! command -v fc-list >/dev/null 2>&1; then
        printf 'missing-tool\t%s\n' fontconfig
        return 0
    fi
    inventory=$(fc-list --format='%{family}\n') || return 1
    inventory=$(printf '%s\n' "$inventory" | tr ',' '\n' | LC_ALL=C sort -u) || return 1
    while IFS= read -r family; do
        case "$family" in
            'Symbols Nerd Font'*|'Symbols Nerd Fonts'*) continue ;;
            "$preferred") chosen=$family; break ;;
            *' Nerd Font Mono') [[ -n "$chosen" ]] || chosen=$family ;;
        esac
    done <<< "$inventory"
    if [[ -n "$chosen" ]]; then
        printf 'existing\t%s\n' "$chosen"
    else
        printf 'install\t%s\n' "$preferred"
    fi
}

# Pinned upstream archive; extract only the selected faces and original license.
fonts_fetch() {
    local archive="$1"
    curl --fail --silent --show-error --location --proto '=https' \
        --proto-redir '=https' --connect-timeout 20 --max-time 180 \
        --output "$archive" \
        'https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.tar.xz' || return 1
    printf '%s  %s\n' 'ef552a3e638f25125c6ad4c51176a6adcdce295ab1d2ffacf0db060caf8c1582' "$archive" | sha256sum --check --strict --status
}

# Keep the font bundle separate from the configuration transaction. Never
# replace an existing directory, including one created by a previous run.
fonts_install() (
    local plan state family base dest stage file parent
    local -a faces=(JetBrainsMonoNerdFontMono-Regular.ttf JetBrainsMonoNerdFontMono-Bold.ttf JetBrainsMonoNerdFontMono-Italic.ttf JetBrainsMonoNerdFontMono-BoldItalic.ttf)
    [[ ${GRAPHITE_SELECTED_PROFILE:-} != server ]] || { log_info 'Server: local fonts skipped.'; return 0; }
    require_non_root
    [[ ${XDG_DATA_HOME:-$HOME/.local/share} == "$HOME/.local/share" ]] || return 1
    plan=$(fonts_plan) || return 1
    IFS=$'\t' read -r state family <<< "$plan"
    if [[ "$state" == existing ]]; then log_success "Existing font retained: $family"; return 0; fi
    [[ "$state" == install ]] || { log_error 'Fontconfig is required.'; return 1; }
    for file in curl tar xz sha256sum fc-cache fc-scan; do require_command "$file"; done
    base="$HOME/.local/share/fonts"
    dest="$base/walexnet-graphite-jetbrainsmono-3.4.0"
    backup_safe_directory_path "$base" || return 1
    [[ -d "$HOME" && -O "$HOME" ]] || return 1
    for parent in "$HOME/.local" "$HOME/.local/share" "$base"; do
        [[ ! -e "$parent" || -O "$parent" ]] || return 1
    done
    [[ ! -e "$dest" && ! -L "$dest" ]] || { log_error "Font destination already exists: $dest; refusing to replace it."; return 1; }
    mkdir -p -- "$base" || return 1
    stage=$(mktemp -d -- "$base/.graphite-font-XXXXXX") || return 1
    trap 'rm -rf -- "$stage"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    mkdir -- "$stage/bundle" || return 1
    fonts_fetch "$stage/archive.tar.xz" || { log_error 'Font download or checksum verification failed.'; return 1; }
    for file in "${faces[@]}" OFL.txt; do
        # Stream exact members to regular files rather than extracting paths.
        tar -xOf "$stage/archive.tar.xz" -- "$file" > "$stage/bundle/$file" || return 1
        [[ -s "$stage/bundle/$file" ]] || return 1
        chmod 644 "$stage/bundle/$file" || return 1
    done
    for file in "${faces[@]}"; do
        family=$(fc-scan --format='%{family}\n' "$stage/bundle/$file") || return 1
        [[ ",$family," == *',JetBrainsMono Nerd Font Mono,'* || "$family" == 'JetBrainsMono Nerd Font Mono,'* ]] || { log_error "Unexpected font family: $family"; return 1; }
    done
    (cd -- "$stage/bundle" && sha256sum -- "${faces[@]}" OFL.txt > SHA256SUMS) || return 1
    chmod 644 "$stage/bundle/SHA256SUMS" || return 1
    chmod 755 "$stage/bundle" || return 1
    backup_safe_directory_path "$base" || return 1
    mv -Tn -- "$stage/bundle" "$dest" || return 1
    [[ ! -e "$stage/bundle" ]] || { log_error 'Font destination appeared during installation.'; return 1; }
    fc-cache -f "$base" || { log_error "Font files installed at $dest; cache refresh failed."; return 1; }
    plan=$(fonts_plan) || return 1
    [[ "$plan" == $'existing\tJetBrainsMono Nerd Font Mono' ]] || { log_error 'Fontconfig did not detect the installed family.'; return 1; }
    log_success "Installed JetBrainsMono Nerd Font Mono: $dest"
)
