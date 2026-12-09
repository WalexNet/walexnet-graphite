#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Historical adoption: no writes to HOME configuration files.
adoption_plan() (
    local LC_ALL=C
    local index id d kind dst extra mod component src mode state cmds p hash oldmode
    local -A first=() kinds=() registered=() ambiguous=() seen=()
    backup_init_state || return 1
    index=$(registry_index) || return 1
    while IFS=$'\t' read -r mod component dst extra; do
        [[ -z "$dst" ]] || registered[$dst]=1
    done <<< "$index"
    # A previously registered (including uninstalled) path is never a historical adoption candidate.
    local journals n journal
    journals=$(registry_journals) || return 1
    if [[ -n "$journals" ]]; then
        while IFS=$'\t' read -r n journal; do
            while IFS=$'\t' read -r mod component dst extra; do
                [[ -z "$dst" ]] || registered[$dst]=1
            done < "$GRAPHITE_BACKUP_ROOT/$journal/registry.tsv"
        done <<< "$journals"
    fi
    # Timestamp order is only a historical approximation; refuse ties per path.
    for d in "$GRAPHITE_BACKUP_ROOT"/*; do
        [[ -e "$d/transaction.status" || -L "$d/transaction.status" ]] || continue
        id=${d##*/}
        backup_open "$id" || return 1
        [[ -f "$d/transaction.status" && ! -L "$d/transaction.status" ]] || return 1
        [[ $(cat "$d/transaction.status") == completed ]] || continue
        [[ ! -e "$d/registry.tsv" && ! -L "$d/registry.tsv" ]] || continue
        grep -Fxq "home=$HOME" "$d/metadata.conf" || return 1
        while IFS=$'\t' read -r kind dst extra; do
            [[ -z "$extra" ]] && backup_path_allowed "$dst" || return 1
            [[ ! ${seen[$id:$dst]+x} ]] || return 1
            seen[$id:$dst]=1
            case "$kind" in file|absent|link) ;; *) return 1;; esac
            if [[ ! ${first[$dst]+x} ]]; then first[$dst]=$id; kinds[$dst]=$kind
            elif [[ ${first[$dst]%-*} == "${id%-*}" ]]; then ambiguous[$dst]=1; fi
        done < "$d/manifest.tsv"
    done
    # The current ready manifest is the exact allowlist, not the broad backup allowlist.
    while IFS=$'\t' read -r mod component cmds src dst mode state extra; do
        [[ -n "$mod" && "$mod" != \#* && "$state" == ready ]] || continue
        adoption_candidate "$mod" "$component" "$GRAPHITE_ROOT/configs/$src" "$dst" "$mode" || return 1
    done < "$GRAPHITE_ROOT/configs/manifest.tsv"
    for p in LICENSE transient-prompt.zsh-theme; do
        adoption_candidate terminal zsh "$GRAPHITE_ROOT/vendor/zsh-transient-prompt/$p" ".config/zsh/zsh-transient-prompt/$p" 644 || return 1
    done
)

# Uses dynamically scoped maps from adoption_plan.
adoption_candidate() {
    local mod=$1 component=$2 src=$3 dst=$4 mode=$5 id kind original hash parent p
    [[ "$mode" == 644 && "$mod" == "$(registry_module "$component")" ]] || return 1
    backup_path_allowed "$dst" || return 1
    case "$dst" in .config/zsh/local.zsh|.config/zsh/aliases.local.zsh|.config/kitty/local.conf|.config/kitty/sessions/*|.config/micro/buffers/*) return 1;; esac
    [[ ! ${registered[$dst]+x} && ${first[$dst]+x} && ! ${ambiguous[$dst]+x} ]] || return 0
    id=${first[$dst]}; kind=${kinds[$dst]}
    [[ "$kind" != link ]] || return 0
    backup_check_path "$dst" >&2 || return 0
    [[ -f "$src" && ! -L "$src" && -f "$HOME/$dst" && ! -L "$HOME/$dst" ]] || return 0
    cmp -s -- "$src" "$HOME/$dst" && [[ $(stat -c %a -- "$HOME/$dst") == "$mode" ]] || return 0
    original=-
    if [[ "$kind" == file ]]; then
        parent="$GRAPHITE_BACKUP_ROOT/$id/files/${dst%/*}"
        [[ "$dst" == */* ]] || parent="$GRAPHITE_BACKUP_ROOT/$id/files"
        backup_safe_directory_path "$parent" >&2 || return 1
        p="$GRAPHITE_BACKUP_ROOT/$id/files/$dst"
        [[ -f "$p" && ! -L "$p" && -O "$p" ]] || return 1
        original=$(stat -c %a -- "$p") || return 1
    fi
    hash=$(sha256sum < "$HOME/$dst") || return 1
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$mod" "$component" "$dst" "$kind" "$original" "${hash%% *}" "$mode" "$id"
}

adoption_commit() (
    local plan=$1 current journals n id seq=0 mod component dst kind original hash mode first target
    [[ -n "$plan" ]] || return 0
    current=$(adoption_plan) || return 1
    [[ "$current" == "$plan" ]] || return 1
    journals=$(registry_journals) || return 1
    if [[ -n "$journals" ]]; then while IFS=$'\t' read -r n id; do seq=$n; done <<< "$journals"; fi
    (( seq < 999999999 )) || return 1
    GRAPHITE_DRY_RUN=0
    backup_begin || return 1
    transaction_status preparing || return 1
    printf 'historical-adoption\n' > "$GRAPHITE_BACKUP_DIR/adoption.kind" || return 1
    printf '%s\n' "$((seq+1))" > "$GRAPHITE_BACKUP_DIR/registry.sequence" || return 1
    : > "$GRAPHITE_BACKUP_DIR/registry.tsv" || return 1
    : > "$GRAPHITE_BACKUP_DIR/adoption.sources.tsv" || return 1
    while IFS=$'\t' read -r mod component dst kind original hash mode first; do
        if [[ "$kind" == file ]]; then
            target="$GRAPHITE_BACKUP_DIR/files/$dst"
            mkdir -p -- "${target%/*}" && cp -a -- "$GRAPHITE_BACKUP_ROOT/$first/files/$dst" "$target" || return 1
        fi
        printf '%s\t%s\n' "$kind" "$dst" >> "$GRAPHITE_BACKUP_DIR/manifest.tsv" || return 1
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$mod" "$component" "$dst" "$kind" "$original" "$hash" "$mode" >> "$GRAPHITE_BACKUP_DIR/registry.tsv" || return 1
        printf '%s\t%s\n' "$dst" "$first" >> "$GRAPHITE_BACKUP_DIR/adoption.sources.tsv" || return 1
    done <<< "$plan"
    transaction_status completed || return 1
    log_success "Adoption completed: ${GRAPHITE_BACKUP_DIR##*/}"
)
