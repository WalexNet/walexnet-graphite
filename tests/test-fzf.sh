#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - FZF regression test

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN="$ROOT/configs/zsh/plugins.zsh"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail() {
    printf '[FAIL] %s\n' "$*" >&2
    exit 1
}

printf 'Testing FZF integration...\n'

command -v zsh >/dev/null || fail "zsh not installed"

# Syntax validation
zsh -n "$PLUGIN" || fail "Invalid Zsh syntax"

# Simulated commands for deterministic testing
mkdir -p "$TMP/bin" "$TMP/home"

for cmd in fzf fd fdfind eza bat batcat; do
    printf '#!/bin/sh\nexit 0\n' > "$TMP/bin/$cmd"
    chmod +x "$TMP/bin/$cmd"
done

env -i \
    HOME="$TMP/home" \
    PATH="$TMP/bin:/usr/bin:/bin" \
    TERM=xterm \
    GRAPHITE_PLUGIN="$PLUGIN" \
    zsh -f <<'ZSH'
set -e

assert_equal() {
    if [[ "$1" != "$2" ]]; then
        print -u2 -- "[FAIL] Expected: $2"
        print -u2 -- "       Received: $1"
        exit 1
    fi
}

assert_contains() {
    if [[ "$1" != *"$2"* ]]; then
        print -u2 -- "[FAIL] Missing: $2"
        exit 1
    fi
}

GRAPHITE_ZSH_DIR="$HOME/.config/zsh"

source "$GRAPHITE_PLUGIN"

# Default search commands
assert_equal "$FZF_DEFAULT_COMMAND" \
    "fd --type f --hidden --follow --exclude .git"

assert_equal "$FZF_CTRL_T_COMMAND" \
    "fd --type f --type d --hidden --follow --exclude .git"

assert_equal "$FZF_ALT_C_COMMAND" \
    "fd --type d --hidden --follow --exclude .git"

print -- "[PASS] Default search commands"

# Placeholder integrity
assert_contains "$FZF_CTRL_T_OPTS" '[ -d {} ]'
assert_contains "$FZF_CTRL_T_OPTS" '-- {};'
assert_contains "$FZF_ALT_C_OPTS" '-- {};'

print -- "[PASS] FZF placeholder integrity"

# Preview configuration
assert_contains "$FZF_CTRL_T_OPTS" 'eza --tree'
assert_contains "$FZF_CTRL_T_OPTS" 'bat --color=always'
assert_contains "$FZF_CTRL_T_OPTS" 'batcat --color=always'
assert_contains "$FZF_CTRL_T_OPTS" 'head -n 200'
assert_contains "$FZF_CTRL_T_OPTS" 'ls -la'
assert_contains "$FZF_ALT_C_OPTS" 'eza --tree'

print -- "[PASS] Preview configuration"

# Idempotency
original_ctrl_t="$FZF_CTRL_T_OPTS"
original_alt_c="$FZF_ALT_C_OPTS"

source "$GRAPHITE_PLUGIN"

assert_equal "$FZF_CTRL_T_OPTS" "$original_ctrl_t"
assert_equal "$FZF_ALT_C_OPTS" "$original_alt_c"

print -- "[PASS] Configuration idempotency"

# User-defined preferences
export FZF_DEFAULT_OPTS="--height=40%"
export FZF_DEFAULT_COMMAND="custom-files"
export FZF_CTRL_T_COMMAND="custom-search"
export FZF_ALT_C_COMMAND="custom-directories"
export FZF_CTRL_T_OPTS="--preview 'custom-preview {}'"
export FZF_ALT_C_OPTS="--preview 'custom-tree {}'"

source "$GRAPHITE_PLUGIN"

assert_equal "$FZF_DEFAULT_OPTS" "--height=40%"
assert_equal "$FZF_DEFAULT_COMMAND" "custom-files"
assert_equal "$FZF_CTRL_T_COMMAND" "custom-search"
assert_equal "$FZF_ALT_C_COMMAND" "custom-directories"
assert_equal "$FZF_CTRL_T_OPTS" "--preview 'custom-preview {}'"
assert_equal "$FZF_ALT_C_OPTS" "--preview 'custom-tree {}'"

print -- "[PASS] User preferences preserved"
ZSH

printf '[PASS] FZF integration tests completed\n'
