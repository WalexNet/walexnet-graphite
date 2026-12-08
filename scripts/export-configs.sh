#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET
#
# Manifest-based configuration exporter

set -euo pipefail

umask 077

ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &&
    pwd -P
)"

MANIFEST="$ROOT/configs/manifest.tsv"

DRY_RUN=0
EXPORTED=0
MISSING=0
SKIPPED=0
REJECTED=0
TOTAL=0

declare -a SOURCES=()
declare -a DESTINATIONS=()

show_help() {
    cat <<EOF
WalexNET Graphite - Configuration exporter

Usage:
    $(basename "$0") [OPTIONS]

Options:
    --dry-run    Preview configuration export
    -h, --help   Show this help

Exports ready configurations declared in manifest.tsv.
Does not modify the repository or user configurations.
EOF
}

while (( $# > 0 )); do
    case "$1" in
        --dry-run)
            DRY_RUN=1
            ;;

        -h|--help)
            show_help
            exit 0
            ;;

        *)
            printf 'Unknown option: %s\n' "$1" >&2
            exit 1
            ;;
    esac

    shift
done

if (( EUID == 0 )); then
    echo "Run as a regular user." >&2
    exit 1
fi

if [[ ! -r "$MANIFEST" ]]; then
    echo "Manifest not found: $MANIFEST" >&2
    exit 1
fi

safe_relative_path() {
    local path="$1"
    local part
    local -a parts=()

    [[ -n "$path" && "$path" != /* ]] || return 1
    [[ "$path" != */ && "$path" != *//* ]] || return 1
    [[ "$path" != *$'\n'* && "$path" != *$'\r'* ]] || return 1

    IFS=/ read -r -a parts <<< "$path"

    for part in "${parts[@]}"; do
        [[ -n "$part" ]] || return 1
        [[ "$part" != "." && "$part" != ".." ]] || return 1
    done

    return 0
}

has_symlink() {
    local base="$1"
    local relative="$2"
    local part
    local current="$base"
    local -a parts=()

    IFS=/ read -r -a parts <<< "$relative"

    for part in "${parts[@]}"; do
        current="$current/$part"

        if [[ -L "$current" ]]; then
            return 0
        fi
    done

    return 1
}

show_summary() {
    echo
    echo "=========================================="
    echo " Export summary"
    echo "=========================================="

    printf '%-25s %s\n' \
        "Manifest entries:" "$TOTAL" \
        "Selected:" "${#SOURCES[@]}" \
        "Exported:" "$EXPORTED" \
        "Missing locally:" "$MISSING" \
        "Skipped:" "$SKIPPED" \
        "Rejected:" "$REJECTED"
}

echo "=========================================="
echo " WalexNET Graphite - Configuration export"
echo "=========================================="
echo

if (( DRY_RUN == 1 )); then
    echo "Mode: dry-run"
else
    echo "Mode: export"
fi

echo

while IFS=$'\t' read -r \
    module component commands source destination mode status
do
    [[ -n "$module" && "$module" != \#* ]] || continue

    TOTAL=$((TOTAL + 1))

    if [[ "$status" != "ready" ]]; then
        printf '[SKIP]    %s (%s)\n' "$source" "$status"
        SKIPPED=$((SKIPPED + 1))
        continue
    fi

    if ! safe_relative_path "$source" ||
       ! safe_relative_path "$destination"; then

        printf '[REJECT]  Unsafe manifest path: %s\n' "$source"
        REJECTED=$((REJECTED + 1))
        continue
    fi

    if has_symlink "$HOME" "$destination"; then
        printf '[REJECT]  Symbolic link: %s\n' "$destination"
        REJECTED=$((REJECTED + 1))
        continue
    fi

    local_file="$HOME/$destination"

    if [[ ! -f "$local_file" ]]; then
        printf '[MISSING] %s\n' "$destination"
        MISSING=$((MISSING + 1))
        continue
    fi

    if [[ ! -r "$local_file" ]]; then
        printf '[REJECT]  Unreadable file: %s\n' "$destination"
        REJECTED=$((REJECTED + 1))
        continue
    fi

    SOURCES+=("$local_file")
    DESTINATIONS+=("$source")

    printf '[READY]   %s\n' "$source"

done < "$MANIFEST"

if (( REJECTED > 0 )); then
    show_summary
    echo "Export aborted: unsafe configuration entries." >&2
    exit 1
fi

if (( DRY_RUN == 1 )); then
    show_summary

    echo
    echo "Dry-run completed. No files created."
    exit 0
fi

if (( ${#SOURCES[@]} == 0 )); then
    show_summary
    echo "No configurations available for export."
    exit 1
fi

WORKDIR=$(mktemp -d)
OUTPUT=""

trap 'rm -rf -- "$WORKDIR"' EXIT

mkdir -p "$WORKDIR/configs"

for i in "${!SOURCES[@]}"; do

    source_file="${SOURCES[$i]}"
    target="$WORKDIR/configs/${DESTINATIONS[$i]}"

    mkdir -p -- "$(dirname -- "$target")"

    cp -- "$source_file" "$target"
    chmod 600 "$target"

    EXPORTED=$((EXPORTED + 1))

done

TIMESTAMP=$(date +%Y%m%d-%H%M%S)

OUTPUT=$(mktemp \
    "$HOME/graphite-configs-${TIMESTAMP}-XXXXXX.tar.gz")

if ! tar -czf "$OUTPUT" -C "$WORKDIR" configs; then
    rm -f -- "$OUTPUT"
    echo "Archive creation failed." >&2
    exit 1
fi

chmod 600 "$OUTPUT"

show_summary

echo
echo "Archive contents:"
tar -tzf "$OUTPUT"

echo
printf 'Archive created: %s\n' "$OUTPUT"
