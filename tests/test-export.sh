#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET
#
# Manifest-based configuration export tests

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

if (( EUID == 0 )); then
    echo "Run as a regular user." >&2
    exit 1
fi

T=$(mktemp -d /tmp/graphite-export-test-XXXXXX)

trap 'rm -rf -- "$T"' EXIT

export HOME="$T/home"
export XDG_CONFIG_HOME="$HOME/.config"

REPO="$T/repository"

mkdir -p \
    "$REPO/scripts" \
    "$REPO/configs" \
    "$HOME/.config/zsh" \
    "$HOME/.config/kitty/backups" \
    "$HOME/.config/fastfetch" \
    "$HOME/.config/conky" \
    "$HOME/.config/bat/themes"

cp "$ROOT/scripts/export-configs.sh" \
    "$REPO/scripts/export-configs.sh"

EXPORTER="$REPO/scripts/export-configs.sh"
MANIFEST="$REPO/configs/manifest.tsv"

export LC_ALL=C

# --------------------------------------------------
# Test helpers
# --------------------------------------------------

pass() {
    printf '[ OK ] %s\n' "$*"
}

fail() {
    printf '[FAIL] %s\n' "$*" >&2
    exit 1
}

archive_count() {
    find "$HOME" -maxdepth 1 \
        -type f \
        -name 'graphite-configs-*.tar.gz' |
        wc -l
}

manifest_row() {
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$@"
}

# --------------------------------------------------
# Create manifest fixture
# --------------------------------------------------

{
    manifest_row \
        terminal zsh zsh \
        zsh/zshrc .zshrc 644 ready

    manifest_row \
        desktop kitty kitty \
        kitty/kitty.conf .config/kitty/kitty.conf 644 ready

    manifest_row \
        terminal fastfetch fastfetch \
        fastfetch/logo.png .config/fastfetch/logo.png 644 ready

    manifest_row \
        core bat 'bat|batcat' \
        bat/themes/graphite.tmTheme \
        .config/bat/themes/graphite.tmTheme 644 ready

    manifest_row \
        desktop geany geany \
        geany/theme.conf .config/geany/theme.conf 644 ready

    manifest_row \
        desktop conky conky \
        conky/manual.conf .config/conky/manual.conf 644 manual

    manifest_row \
        desktop conky conky \
        conky/experimental.conf \
        .config/conky/experimental.conf 644 experimental

} > "$MANIFEST"

cp "$MANIFEST" "$T/manifest.original"

# --------------------------------------------------
# Create managed configuration fixtures
# --------------------------------------------------

printf 'graphite zsh configuration\n' > "$HOME/.zshrc"

printf 'graphite kitty configuration\n' \
    > "$HOME/.config/kitty/kitty.conf"

printf '\x89PNG\r\n\x1a\n\x00\xff' \
    > "$HOME/.config/fastfetch/logo.png"

printf 'graphite bat theme\n' \
    > "$HOME/.config/bat/themes/graphite.tmTheme"

printf 'manual configuration\n' \
    > "$HOME/.config/conky/manual.conf"

printf 'experimental configuration\n' \
    > "$HOME/.config/conky/experimental.conf"

# Personal and unmanaged files must never be exported.

printf 'personal aliases\n' \
    > "$HOME/.config/zsh/local.zsh"

printf 'personal terminal settings\n' \
    > "$HOME/.config/kitty/local.conf"

printf 'DMS configuration\n' \
    > "$HOME/.config/kitty/dank-theme.conf"

printf 'backup configuration\n' \
    > "$HOME/.config/kitty/backups/kitty.conf"

# --------------------------------------------------
# Test 1: Help
# --------------------------------------------------

bash "$EXPORTER" --help > "$T/help.log"

grep -q -- '--dry-run' "$T/help.log" ||
    fail "Help does not document dry-run"

pass "Help output"

# --------------------------------------------------
# Test 2: Invalid argument
# --------------------------------------------------

if bash "$EXPORTER" --invalid-option \
    > "$T/invalid.log" 2>&1; then

    fail "Invalid argument accepted"

fi

pass "Invalid arguments rejected"

# --------------------------------------------------
# Test 3: Dry-run
# --------------------------------------------------

bash "$EXPORTER" --dry-run > "$T/dry-run.log"

[[ $(archive_count) == 0 ]] ||
    fail "Dry-run created an archive"

grep -Eq '^Selected:[[:space:]]+4$' "$T/dry-run.log" ||
    fail "Incorrect selected file count"

grep -Eq '^Missing locally:[[:space:]]+1$' "$T/dry-run.log" ||
    fail "Incorrect missing file count"

grep -Eq '^Skipped:[[:space:]]+2$' "$T/dry-run.log" ||
    fail "Incorrect skipped file count"

grep -Eq '^Exported:[[:space:]]+0$' "$T/dry-run.log" ||
    fail "Dry-run exported files"

pass "Dry-run does not create files"

# --------------------------------------------------
# Test 4: Real export
# --------------------------------------------------

bash "$EXPORTER" > "$T/export.log"

[[ $(archive_count) == 1 ]] ||
    fail "Expected exactly one archive"

ARCHIVE=$(sed -n \
    's/^Archive created: //p' \
    "$T/export.log")

[[ -f "$ARCHIVE" ]] ||
    fail "Archive not found"

pass "Archive creation"

# --------------------------------------------------
# Test 5: Archive permissions
# --------------------------------------------------

[[ $(stat -c '%a' "$ARCHIVE") == 600 ]] ||
    fail "Unsafe archive permissions"

pass "Archive permissions are 600"

# --------------------------------------------------
# Test 6: Exact manifest selection
# --------------------------------------------------

tar -tzf "$ARCHIVE" |
    grep -v '/$' |
    sort > "$T/archive-files"

cat <<'EOF' | sort > "$T/expected-files"
configs/zsh/zshrc
configs/kitty/kitty.conf
configs/fastfetch/logo.png
configs/bat/themes/graphite.tmTheme
EOF

cmp "$T/expected-files" "$T/archive-files" ||
    fail "Unexpected archive contents"

pass "Only ready manifest entries exported"

# --------------------------------------------------
# Test 7: Extract and validate contents
# --------------------------------------------------

mkdir -p "$T/extracted"

tar -xzf "$ARCHIVE" -C "$T/extracted"

cmp "$HOME/.zshrc" \
    "$T/extracted/configs/zsh/zshrc"

cmp "$HOME/.config/kitty/kitty.conf" \
    "$T/extracted/configs/kitty/kitty.conf"

cmp "$HOME/.config/fastfetch/logo.png" \
    "$T/extracted/configs/fastfetch/logo.png"

cmp "$HOME/.config/bat/themes/graphite.tmTheme" \
    "$T/extracted/configs/bat/themes/graphite.tmTheme"

pass "Text and binary file integrity"

# --------------------------------------------------
# Test 8: Personal files excluded
# --------------------------------------------------

if grep -Eq \
    'local\.zsh|local\.conf|dank-|backups/|conky/' \
    "$T/archive-files"; then

    fail "Personal or unmanaged files exported"

fi

pass "Personal, DMS and backup files excluded"

# --------------------------------------------------
# Test 9: Symbolic link rejection
# --------------------------------------------------

mv "$HOME/.zshrc" "$HOME/zshrc.original"

ln -s "$HOME/zshrc.original" "$HOME/.zshrc"

if bash "$EXPORTER" \
    > "$T/symlink.log" 2>&1; then

    fail "Symbolic link accepted"

fi

[[ $(archive_count) == 1 ]] ||
    fail "Archive created after symbolic link rejection"

rm "$HOME/.zshrc"

mv "$HOME/zshrc.original" "$HOME/.zshrc"

pass "Symbolic links rejected"

# --------------------------------------------------
# Test 10: Symbolic parent directory rejection
# --------------------------------------------------

mv "$HOME/.config/kitty" "$HOME/kitty.original"

ln -s "$HOME/kitty.original" "$HOME/.config/kitty"

if bash "$EXPORTER" \
    > "$T/symlink-directory.log" 2>&1; then

    fail "Symbolic parent directory accepted"

fi

[[ $(archive_count) == 1 ]] ||
    fail "Archive created after directory rejection"

rm "$HOME/.config/kitty"

mv "$HOME/kitty.original" "$HOME/.config/kitty"

pass "Symbolic parent directories rejected"

# --------------------------------------------------
# Test 11: Unsafe source path
# --------------------------------------------------

manifest_row \
    terminal unsafe zsh \
    ../unsafe .zshrc 644 ready >> "$MANIFEST"

if bash "$EXPORTER" \
    > "$T/unsafe-source.log" 2>&1; then

    fail "Unsafe source path accepted"

fi

[[ $(archive_count) == 1 ]] ||
    fail "Archive created after unsafe source rejection"

cp "$T/manifest.original" "$MANIFEST"

pass "Unsafe source paths rejected"

# --------------------------------------------------
# Test 12: Unsafe destination path
# --------------------------------------------------

manifest_row \
    terminal unsafe zsh \
    unsafe/config ../outside 644 ready >> "$MANIFEST"

if bash "$EXPORTER" \
    > "$T/unsafe-destination.log" 2>&1; then

    fail "Unsafe destination path accepted"

fi

[[ $(archive_count) == 1 ]] ||
    fail "Archive created after unsafe destination rejection"

cp "$T/manifest.original" "$MANIFEST"

pass "Unsafe destination paths rejected"

# --------------------------------------------------
# Test 13: Repeated export
# --------------------------------------------------

bash "$EXPORTER" > "$T/repeated.log"

[[ $(archive_count) == 2 ]] ||
    fail "Repeated export overwrote previous archive"

pass "Repeated exports preserve previous archives"

# --------------------------------------------------
# Test 14: Original files preserved
# --------------------------------------------------

cmp "$MANIFEST" "$T/manifest.original"

[[ $(cat "$HOME/.zshrc") == \
    'graphite zsh configuration' ]] ||
    fail "Original configuration modified"

[[ $(cat "$HOME/.config/zsh/local.zsh") == \
    'personal aliases' ]] ||
    fail "Personal configuration modified"

[[ $(cat "$HOME/.config/kitty/local.conf") == \
    'personal terminal settings' ]] ||
    fail "Personal terminal configuration modified"

pass "Original configurations preserved"

echo
echo "All configuration export tests passed."
