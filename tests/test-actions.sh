#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/actions.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home"
mkdir -p "$HOME" "$T/bin" "$T/vendor/zsh-transient-prompt"
GRAPHITE_ROOT="$T"
D="$T/vendor/zsh-transient-prompt"
printf 'test license\n' > "$D/LICENSE"
printf 'test plugin\n' > "$D/transient-prompt.zsh-theme"
(cd "$D" && sha256sum LICENSE transient-prompt.zsh-theme > SHA256SUMS)
actions_verify_vendor
# Empty files must fail even with correctly regenerated hashes.
for file in LICENSE transient-prompt.zsh-theme; do
    cp "$D/$file" "$T/saved"
    : > "$D/$file"
    (cd "$D" && sha256sum LICENSE transient-prompt.zsh-theme > SHA256SUMS)
    if actions_verify_vendor >/dev/null 2>&1; then
        printf 'FAIL: accepted empty vendor file: %s\n' "$file" >&2
        exit 1
    fi
    mv "$T/saved" "$D/$file"
    (cd "$D" && sha256sum LICENSE transient-prompt.zsh-theme > SHA256SUMS)
done
if command -v zsh >/dev/null 2>&1; then
    printf 'if then\n' > "$D/transient-prompt.zsh-theme"
    (cd "$D" && sha256sum LICENSE transient-prompt.zsh-theme > SHA256SUMS)
    if actions_verify_vendor >/dev/null 2>&1; then
        printf 'FAIL: accepted invalid Zsh syntax\n' >&2
        exit 1
    fi
    printf 'test plugin\n' > "$D/transient-prompt.zsh-theme"
    (cd "$D" && sha256sum LICENSE transient-prompt.zsh-theme > SHA256SUMS)
fi
printf 'tampered\n' >> "$D/transient-prompt.zsh-theme"
if actions_verify_vendor >/dev/null 2>&1; then exit 1; fi
printf 'test plugin\n' > "$D/transient-prompt.zsh-theme"
cat > "$T/bin/bat" <<'SH'
#!/bin/sh
printf '%s\n' "$*" > "$HOME/bat-called"
SH
chmod +x "$T/bin/bat"
export PATH="$T/bin:$PATH"
manifest_plan() { printf 'candidate\tterminal\tzsh\tzsh/zshrc\t.zshrc\ncandidate\tcore\tbat\tbat/config\t.config/bat/config\n'; }
actions_plan core,terminal
[[ ! -e "$HOME/bat-called" ]]
[[ -z $(ls -A "$HOME") ]]
mkdir -p "$HOME/.config/bat/themes"
touch "$HOME/.config/bat/themes/walexnet-graphite.tmTheme"
XDG_CONFIG_HOME="$HOME/.config" GRAPHITE_DRY_RUN=0 actions_bat_cache
[[ $(cat "$HOME/bat-called") == 'cache --build' ]]
printf 'All action tests passed.\n'
