#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Append-only installation records committed by transaction.status.
registry_module() {
    case "$1" in
        bat) printf core;;
        zsh|starship|fastfetch) printf terminal;;
        micro|vim) printf editors;;
        kitty|xfce-terminal|geany|kate|lazarus) printf desktop;;
        *) return 1;;
    esac
}

# Read committed journals in sequence order, not snapshot timestamp order.
registry_journals() (
    set -o pipefail
    local d seq n status
    local -A seen=()
    backup_init_state || return 1
    for d in "$GRAPHITE_BACKUP_ROOT"/*; do
        [[ -e "$d/registry.tsv" || -L "$d/registry.tsv" ]] || continue
        backup_open "${d##*/}" || return 1
        [[ -f "$d/transaction.status" && ! -L "$d/transaction.status" ]] || return 1
        status=$(cat -- "$d/transaction.status") || return 1
        [[ "$status" == completed ]] || continue
        [[ -f "$d/registry.tsv" && ! -L "$d/registry.tsv" && -f "$d/registry.sequence" && ! -L "$d/registry.sequence" ]] || return 1
        grep -Fxq "home=$HOME" "$d/metadata.conf" || return 1
        seq=$(cat -- "$d/registry.sequence") || return 1
        [[ "$seq" =~ ^[1-9][0-9]{0,8}$ && ! ${seen[$seq]+x} ]] || return 1
        seen[$seq]=1
        printf '%s\t%s\n' "$seq" "${d##*/}"
    done | sort -n -k1,1
)

# Called with the deployment lock held, after all file and cache writes.
# The snapshot's completed marker is the only commit point.
registry_record() {
    local changed="$1" journals seq=0 n id component src dst mod hash mode kind original source_path
    journals=$(registry_journals) || return 1
    if [[ -n "$journals" ]]; then
        while IFS=$'\t' read -r n id; do seq=$n; done <<< "$journals"
    fi
    (( seq < 999999999 )) || return 1
    printf '%s\n' "$((seq+1))" > "$GRAPHITE_BACKUP_DIR/registry.sequence" || return 1
    : > "$GRAPHITE_BACKUP_DIR/registry.tsv" || return 1
    while IFS=$'\t' read -r component src dst; do
        mod=$(registry_module "$component") || return 1
        backup_check_path "$dst" || return 1
        [[ -f "$HOME/$dst" && ! -L "$HOME/$dst" ]] || return 1
        case "$src" in vendor/zsh-transient-prompt/*) source_path="$GRAPHITE_ROOT/$src" ;; *) source_path="$GRAPHITE_ROOT/configs/$src" ;; esac
        cmp -s -- "$source_path" "$HOME/$dst" || return 1
        hash=$(sha256sum < "$HOME/$dst") || return 1
        hash=${hash%% *}
        mode=$(stat -c '%a' -- "$HOME/$dst") || return 1
        [[ "$mode" == 644 ]] || return 1
        kind=$(awk -F '\t' -v p="$dst" '$2==p {print $1}' "$GRAPHITE_BACKUP_DIR/manifest.tsv") || return 1
        case "$kind" in file|absent) ;; *) return 1;; esac
        original=-
        if [[ "$kind" == file ]]; then
            original=$(stat -c '%a' -- "$GRAPHITE_BACKUP_DIR/files/$dst") || return 1
        fi
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$mod" "$component" "$dst" "$kind" "$original" "$hash" "$mode" >> "$GRAPHITE_BACKUP_DIR/registry.tsv" || return 1
    done <<< "$changed"
}

# Build the index from committed journals. First original is immutable;
# later records update only the expected installed state.
registry_index() (
    local journals n id mod component dst kind original hash mode extra d cutoff="${1:-999999999}"
    local -A first=() last=() orig=() origmode=() modules=() components=() hashes=() modes=() seen=()
    journals=$(registry_journals) || return 1
    [[ -n "$journals" ]] || return 0
    while IFS=$'\t' read -r n id; do
        (( n <= cutoff )) || break
        backup_open "$id" || return 1
        d=$GRAPHITE_BACKUP_DIR
        while IFS=$'\t' read -r mod component dst kind original hash mode extra; do
            [[ -z "$extra" && "$mod" == "$(registry_module "$component")" && "$hash" =~ ^[0-9a-f]{64}$ && "$mode" == 644 ]] || return 1
            backup_path_allowed "$dst" || return 1
            case "$dst" in .config/zsh/local.zsh|.config/zsh/aliases.local.zsh|.config/kitty/local.conf|.config/kitty/sessions/*|.config/micro/buffers/*) return 1;; esac
            [[ ! ${seen[$id:$dst]+x} ]] || return 1
            seen[$id:$dst]=1
            if [[ "$kind" == removed ]]; then
                [[ -f "$d/uninstall.kind" && ! -L "$d/uninstall.kind" && $(cat "$d/uninstall.kind") == uninstall &&
                   ${first[$dst]+x} && ${modules[$dst]} == "$mod" && ${components[$dst]} == "$component" &&
                   ${hashes[$dst]} == "$hash" && ${modes[$dst]} == "$mode" && "$original" == - ]] || return 1
                grep -Fxq "file"$'\t'"$dst" "$d/manifest.tsv" || return 1
                [[ -f "$d/files/$dst" && ! -L "$d/files/$dst" ]] || return 1
                unset 'first[$dst]' 'last[$dst]' 'orig[$dst]' 'origmode[$dst]' 'modules[$dst]' 'components[$dst]' 'hashes[$dst]' 'modes[$dst]'
                continue
            fi
            grep -Fxq "$kind"$'\t'"$dst" "$d/manifest.tsv" || return 1
            case "$kind" in
                absent) [[ "$original" == - ]] || return 1;;
                file) [[ "$original" =~ ^[0-7]{3,4}$ && -f "$d/files/$dst" && ! -L "$d/files/$dst" ]] || return 1;;
                *) return 1;;
            esac
            if [[ ! ${first[$dst]+x} ]]; then
                first[$dst]=$id; orig[$dst]=$kind; origmode[$dst]=$original
            fi
            last[$dst]=$id; modules[$dst]=$mod; components[$dst]=$component; hashes[$dst]=$hash; modes[$dst]=$mode
        done < "$d/registry.tsv"
    done <<< "$journals"
    for dst in "${!first[@]}"; do
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "${modules[$dst]}" "${components[$dst]}" "$dst" "${orig[$dst]}" "${origmode[$dst]}" "${hashes[$dst]}" "${modes[$dst]}" "${first[$dst]}" "${last[$dst]}"
    done | LC_ALL=C sort -t $'\t' -k3,3
)

registry_status() {
    local index mod component dst kind original hash mode first last actual state
    index=$(registry_index) || return 1
    printf 'MODULE\tCOMPONENT\tSTATUS\tDESTINATION\n'
    [[ -n "$index" ]] || { log_info 'No registered files. Existing installations are not adopted automatically.'; return 0; }
    while IFS=$'\t' read -r mod component dst kind original hash mode first last; do
        if ! backup_check_path "$dst" || [[ -L "$HOME/$dst" || ( -e "$HOME/$dst" && ! -f "$HOME/$dst" ) ]]; then state=conflict
        elif [[ ! -e "$HOME/$dst" ]]; then state=missing
        else
            actual=$(sha256sum < "$HOME/$dst") || return 1
            if [[ "${actual%% *}" == "$hash" && $(stat -c '%a' -- "$HOME/$dst") == "$mode" ]]; then state=managed; else state=modified; fi
        fi
        printf '%s\t%s\t%s\t%s\n' "$mod" "$component" "$state" "$dst"
    done <<< "$index"
}
