#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite - Kate integration tests

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

if (( EUID == 0 )); then
    echo 'Run as a regular user.' >&2
    exit 1
fi

for lib in \
    common backup config manifest actions preflight \
    transaction uninstall adoption undo-uninstall
do
    source "$ROOT/lib/$lib.sh"
done

GRAPHITE_SANDBOX=$(mktemp -d /tmp/graphite-kate-XXXXXX)
T="$GRAPHITE_SANDBOX"

trap 'rm -rf -- "$GRAPHITE_SANDBOX"' EXIT

export HOME="$T/home"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$T/state"
export XDG_CACHE_HOME="$T/cache"
export ZDOTDIR="$HOME"

GRAPHITE_ROOT="$T/project"

SRC="kate/walexnet-graphite.theme"
DST=".local/share/org.kde.syntax-highlighting/themes/walexnet-graphite.theme"

THEME="$HOME/$DST"
THEME_DIR="${THEME%/*}"
SOURCE="$GRAPHITE_ROOT/configs/$SRC"

mkdir -p \
    "$HOME" \
    "$T/bin" \
    "$T/outside" \
    "$GRAPHITE_ROOT/configs/kate" \
    "$GRAPHITE_ROOT/scripts"

pass() {
    printf '[ OK ] %s\n' "$*"
}

fail() {
    printf '[FAIL] %s\n' "$*" >&2
    exit 1
}

# --------------------------------------------------
# 1. Validate the real manifest and theme source
# --------------------------------------------------

entry=$(printf 'desktop\tkate\tkate\t%s\t%s\t644\tready' \
    "$SRC" "$DST")

grep -Fxq "$entry" "$ROOT/configs/manifest.tsv" ||
    fail "Kate manifest entry missing or invalid"

[[ -f "$ROOT/configs/$SRC" && ! -L "$ROOT/configs/$SRC" ]] ||
    fail "Kate theme source missing or unsafe"

cp "$ROOT/configs/$SRC" "$SOURCE"

printf '%s\n' "$entry" > "$GRAPHITE_ROOT/configs/manifest.tsv"

cp "$ROOT/scripts/export-configs.sh" \
    "$GRAPHITE_ROOT/scripts/export-configs.sh"

pass "Kate manifest and theme source"

# --------------------------------------------------
# 2. Deterministic executable detection
# --------------------------------------------------

# Override only command detection for Kate. Other
# system commands continue to use the real environment.

KATE_AVAILABLE=1

command() {
    if [[ $# == 2 && "$1" == -v && "$2" == kate ]]; then
        if [[ "$KATE_AVAILABLE" == 1 ]]; then
            printf '%s\n' "$T/bin/kate"
            return 0
        fi

        return 1
    fi

    builtin command "$@"
}

printf '#!/bin/sh\nexit 0\n' > "$T/bin/kate"
chmod 755 "$T/bin/kate"

export DISPLAY=:99
export WAYLAND_DISPLAY=

plan=$(manifest_plan desktop)

grep -Fq "$(printf 'candidate\tdesktop\tkate\t%s\t%s' \
    "$SRC" "$DST")" <<< "$plan" ||
    fail "Available Kate not detected"

pass "Kate detected under X11"

plan=$(DISPLAY= WAYLAND_DISPLAY=wayland-test \
    manifest_plan desktop)

grep -Fq $'candidate\tdesktop\tkate\t' <<< "$plan" ||
    fail "Kate not detected under Wayland"

pass "Kate detected under Wayland"

KATE_AVAILABLE=0

plan=$(manifest_plan desktop)

grep -Fq $'missing-command\tdesktop\tkate\t' <<< "$plan" ||
    fail "Unavailable Kate accepted"

KATE_AVAILABLE=1

pass "Unavailable Kate correctly excluded"

plan=$(DISPLAY= WAYLAND_DISPLAY= manifest_plan desktop)

grep -Fq $'no-desktop-session\tdesktop\tkate\t' <<< "$plan" ||
    fail "Kate accepted without graphical session"

pass "Headless environment correctly excluded"

[[ -z $(manifest_plan editors) ]] ||
    fail "Kate incorrectly assigned to editors"

pass "Kate belongs exclusively to desktop"

# --------------------------------------------------
# 3. Destination security
# --------------------------------------------------

backup_path_allowed "$DST" ||
    fail "Graphite theme destination rejected"

for path in \
    ".local/share/org.kde.syntax-highlighting/themes/other.theme" \
    ".local/share/org.kde.syntax-highlighting/themes/Breeze.theme" \
    ".local/share/org.kde.syntax-highlighting/themes/../other.theme" \
    ".config/katerc" \
    ".config/kate/katemetainfos" \
    ".config/kdeglobals" \
    ".config/plasma-org.kde.plasma.desktop-appletsrc"
do
    if backup_path_allowed "$path"; then
        fail "Unauthorized destination accepted: $path"
    fi
done

pass "Only the Graphite Kate theme is authorized"

# --------------------------------------------------
# 4. Read-only preflight
# --------------------------------------------------

preflight_configs desktop

[[ -z $(ls -A "$HOME") && ! -e "$XDG_STATE_HOME" ]] ||
    fail "Preflight modified HOME or state"

pass "Preflight is read-only"

if XDG_DATA_HOME="$T/custom-data" preflight_configs desktop; then
    fail "Unsupported custom XDG_DATA_HOME accepted"
fi

pass "Custom XDG_DATA_HOME rejected"

# --------------------------------------------------
# 5. Symbolic link protection
# --------------------------------------------------

mkdir -p "$(dirname "$THEME_DIR")"

ln -s "$T/outside" "$THEME_DIR"

if preflight_configs desktop; then
    fail "Symbolic theme directory accepted"
fi

rm -- "$THEME_DIR"

mkdir -p "$THEME_DIR"

ln -s "$T/outside/theme" "$THEME"

if preflight_configs desktop; then
    fail "Symbolic theme file accepted"
fi

rm -- "$THEME"

[[ -z $(ls -A "$T/outside") ]] ||
    fail "External directory modified"

pass "Symbolic files and parent directories rejected"

# --------------------------------------------------
# 6. Preserve unrelated themes and preferences
# --------------------------------------------------

OTHER="$THEME_DIR/other.theme"

printf 'unmanaged theme\n' > "$OTHER"
chmod 600 "$OTHER"

mkdir -p "$HOME/.config"

printf 'personal Kate configuration\n' > "$HOME/.config/katerc"
printf 'personal KDE configuration\n' > "$HOME/.config/kdeglobals"

# --------------------------------------------------
# 7. Fresh installation
# --------------------------------------------------

[[ -z $(registry_index) ]] ||
    fail "Registry is not initially empty"

transaction_run desktop

[[ -f "$THEME" && ! -L "$THEME" ]] ||
    fail "Kate theme not installed"

cmp "$SOURCE" "$THEME" ||
    fail "Installed theme differs from repository"

[[ $(stat -c '%a' "$THEME") == 644 ]] ||
    fail "Incorrect theme permissions"

index=$(registry_index)

[[ $(wc -l <<< "$index") == 1 ]] ||
    fail "Unexpected registry entry count"

grep -Fq "$(printf 'desktop\tkate\t%s\t' "$DST")" <<< "$index" ||
    fail "Kate registry entry missing"

pass "Fresh installation and registry"

# --------------------------------------------------
# 8. Idempotent installation
# --------------------------------------------------

before=$(backup_list)

transaction_run desktop

[[ $(registry_index) == "$index" ]] ||
    fail "Repeated installation changed registry"

[[ $(backup_list) == "$before" ]] ||
    fail "Repeated installation created another snapshot"

pass "Repeated installation is idempotent"

# --------------------------------------------------
# 9. Manifest-based export
# --------------------------------------------------

EXPORTER="$GRAPHITE_ROOT/scripts/export-configs.sh"

bash "$EXPORTER" --dry-run > "$T/export-plan.log"

grep -Fq "[READY]   $SRC" "$T/export-plan.log" ||
    fail "Kate theme missing from export plan"

[[ -z $(find "$HOME" -maxdepth 1 \
    -name 'graphite-configs-*.tar.gz' -print) ]] ||
    fail "Dry-run created an export archive"

bash "$EXPORTER" > "$T/export.log"

archive=$(sed -n 's/^Archive created: //p' "$T/export.log")

[[ -f "$archive" ]] ||
    fail "Export archive not created"

[[ $(stat -c '%a' "$archive") == 600 ]] ||
    fail "Incorrect export permissions"

files=$(tar -tzf "$archive" | grep -v '/$')

[[ "$files" == "configs/$SRC" ]] ||
    fail "Unexpected files included in export"

tar -xOf "$archive" "configs/$SRC" > "$T/exported.theme"

cmp "$SOURCE" "$T/exported.theme" ||
    fail "Exported theme differs from source"

pass "Kate export preserves contents and excludes personal files"

# --------------------------------------------------
# 10. Fresh installation removal
# --------------------------------------------------

plan=$(uninstall_plan desktop)

grep -Fq "$(printf 'desktop\tkate\tremove\t%s' "$DST")" \
    <<< "$plan" ||
    fail "Kate removal not planned"

uninstall_run desktop

[[ ! -e "$THEME" && -z $(registry_index) ]] ||
    fail "Fresh installation not removed"

[[ $(cat "$OTHER") == 'unmanaged theme' ]] ||
    fail "Unmanaged theme modified"

pass "Fresh installation removed without affecting other themes"

# --------------------------------------------------
# 11. Preserve a pre-existing theme
# --------------------------------------------------

printf 'original Kate theme\n' > "$THEME"
chmod 600 "$THEME"

transaction_run desktop

cmp "$SOURCE" "$THEME" ||
    fail "Pre-existing theme not replaced"

index=$(registry_index)

first=$(awk -F '\t' -v dst="$DST" \
    '$3 == dst {print $8}' <<< "$index")

[[ -n "$first" ]] ||
    fail "Original snapshot missing"

backup_open "$first"

[[ $(cat "$GRAPHITE_BACKUP_DIR/files/$DST") == \
    'original Kate theme' ]] ||
    fail "Original theme not preserved"

[[ $(stat -c '%a' "$GRAPHITE_BACKUP_DIR/files/$DST") == 600 ]] ||
    fail "Original permissions not preserved"

pass "Pre-existing theme backed up"

# --------------------------------------------------
# 12. Restore original theme on uninstall
# --------------------------------------------------

plan=$(uninstall_plan desktop)

grep -Fq "$(printf 'desktop\tkate\trestore\t%s' "$DST")" \
    <<< "$plan" ||
    fail "Original theme restoration not planned"

uninstall_run desktop

[[ $(cat "$THEME") == 'original Kate theme' ]] ||
    fail "Original theme not restored"

[[ $(stat -c '%a' "$THEME") == 600 ]] ||
    fail "Original permissions not restored"

[[ -z $(registry_index) ]] ||
    fail "Registry entry retained after restoration"

pass "Original theme and permissions restored"

# --------------------------------------------------
# 13. Unmanaged identical theme
# --------------------------------------------------

install -m 644 "$SOURCE" "$THEME"

transaction_run desktop

[[ -z $(registry_index) ]] ||
    fail "Identical unmanaged theme incorrectly acquired"

[[ -z $(adoption_plan) ]] ||
    fail "Unmanaged theme adopted without provenance"

uninstall_run desktop

cmp "$SOURCE" "$THEME" ||
    fail "Unmanaged theme removed or modified"

pass "Identical unmanaged theme remains user-owned"

# --------------------------------------------------
# 14. Historical adoption in a separate sandbox
# --------------------------------------------------

(
    export HOME="$T/adoption-home"
    export XDG_CONFIG_HOME="$HOME/.config"
    export XDG_DATA_HOME="$HOME/.local/share"
    export XDG_STATE_HOME="$T/adoption-state"
    export XDG_CACHE_HOME="$T/adoption-cache"
    export ZDOTDIR="$HOME"

    mkdir -p "$HOME/$(dirname "$DST")"

    printf 'legacy original theme\n' > "$HOME/$DST"
    chmod 600 "$HOME/$DST"

    GRAPHITE_DRY_RUN=0

    backup_lock
    backup_begin
    backup_capture "$DST"
    transaction_status completed

    install -m 644 "$SOURCE" "$HOME/$DST"

    plan=$(adoption_plan)

    [[ -n "$plan" ]] ||
        fail "Historical adoption not planned"

    [[ -z $(registry_index) ]] ||
        fail "Adoption planning modified registry"

    adoption_commit "$plan"

    index=$(registry_index)

    grep -Fq "$(printf 'desktop\tkate\t%s\t' "$DST")" \
        <<< "$index" ||
        fail "Adopted Kate theme not registered"

    [[ -z $(adoption_plan) ]] ||
        fail "Repeated adoption not idempotent"

    cmp "$SOURCE" "$HOME/$DST" ||
        fail "Adoption modified theme"
)

pass "Historical adoption requires valid provenance"

# --------------------------------------------------
# 15. Protect a modified managed theme
# --------------------------------------------------

rm -- "$THEME"

transaction_run desktop

index=$(registry_index)

printf '\npersonal modifications\n' >> "$THEME"

modified_hash=$(sha256sum < "$THEME")

plan=$(uninstall_plan desktop)

grep -Fq "$(printf 'desktop\tkate\tkeep-modified\t%s' "$DST")" \
    <<< "$plan" ||
    fail "Modified theme not protected"

uninstall_run desktop

[[ $(sha256sum < "$THEME") == "$modified_hash" ]] ||
    fail "Modified theme overwritten or removed"

[[ $(registry_index) == "$index" ]] ||
    fail "Modified theme registry entry lost"

pass "Modified managed theme preserved"

# --------------------------------------------------
# 16. Verify unrelated files remain untouched
# --------------------------------------------------

[[ $(cat "$OTHER") == 'unmanaged theme' ]] ||
    fail "Unrelated theme modified"

[[ $(stat -c '%a' "$OTHER") == 600 ]] ||
    fail "Unrelated theme permissions modified"

[[ $(cat "$HOME/.config/katerc") == \
    'personal Kate configuration' ]] ||
    fail "Kate preferences modified"

[[ $(cat "$HOME/.config/kdeglobals") == \
    'personal KDE configuration' ]] ||
    fail "KDE preferences modified"

pass "Other themes and personal preferences preserved"

printf '\nAll Kate integration tests passed.\n'
