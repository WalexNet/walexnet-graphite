#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - Regression runner
set -uo pipefail

usage() {
    cat <<'HELP'
Usage: scripts/run-tests.sh [--strict] [--log-dir DIRECTORY]
  --strict             Fail if a test reports skipped checks.
  --log-dir DIRECTORY  Parent directory for unique run logs.
  --help               Show this help.
HELP
}

STRICT=0
LOG_BASE="${XDG_STATE_HOME:-$HOME/.local/state}/walexnet-graphite/test-results"
while (( $# )); do
    case "$1" in
        --strict) STRICT=1; shift ;;
        --log-dir)
            if (( $# < 2 )) || [[ -z "$2" || "$2" == --* ]]; then
                echo 'Missing log directory.' >&2; exit 2
            fi
            LOG_BASE=$2; shift 2 ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
done
if (( EUID == 0 )); then
    echo 'Run as a regular user.' >&2; exit 1
fi
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P) || exit 1
# Resolve a relative log directory against the caller's working directory.
mkdir -p -- "$LOG_BASE" || exit 1
LOG_BASE=$(cd -- "$LOG_BASE" && pwd -P) || exit 1
cd -- "$ROOT" || exit 1
VERSION=$(cat VERSION) || exit 1
COMMIT=unavailable
if command -v git >/dev/null 2>&1 && [[ -e .git ]]; then
    COMMIT=$(git rev-parse --short HEAD 2>/dev/null) || COMMIT=unavailable
fi
shopt -s nullglob
TESTS=(tests/test-*.sh)
if (( ${#TESTS[@]} == 0 )); then
    echo 'No tests found.' >&2; exit 1
fi
umask 077
LOGDIR=$(mktemp -d -- "$LOG_BASE/$(date +%Y%m%d-%H%M%S)-XXXXXX") || exit 1
PASSED=0 FAILED=0 PARTIAL=0 TOTAL=0
FAILED_TESTS=() PARTIAL_TESTS=()
GREEN='' RED='' YELLOW='' RESET=''
if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
    GREEN=$'\033[32m'; RED=$'\033[31m'; YELLOW=$'\033[33m'; RESET=$'\033[0m'
fi
START=$(date +%s)
printf '%s\n' '==========================================' ' WalexNET Graphite - Regression suite' '==========================================' ''
printf 'Version: %s\nCommit:  %s\nLogs:    %s\nStrict:  %s\n\n' "$VERSION" "$COMMIT" "$LOGDIR" "$STRICT"
for test in "${TESTS[@]}"; do
    TOTAL=$((TOTAL+1))
    name=${test##*/}
    logfile="$LOGDIR/${name%.sh}.log"
    printf '%-35s' "$name"
    if bash "$test" > "$logfile" 2>&1; then
        if grep -Eq '^[[:space:]]*(\[SKIP\]|SKIP:)' "$logfile"; then
            printf '%s[PARTIAL]%s\n' "$YELLOW" "$RESET"
            PARTIAL=$((PARTIAL+1)); PARTIAL_TESTS+=("$name")
        else
            printf '%s[PASS]%s\n' "$GREEN" "$RESET"
            PASSED=$((PASSED+1))
        fi
    else
        printf '%s[FAIL]%s\n' "$RED" "$RESET"
        FAILED=$((FAILED+1)); FAILED_TESTS+=("$name")
    fi
done
END=$(date +%s)
{
    printf '\n%s\n' '==========================================' ' Regression summary' '=========================================='
    printf '%-20s %s\n' 'Total:' "$TOTAL" 'Passed:' "$PASSED" 'Partial/skipped:' "$PARTIAL" 'Failed:' "$FAILED" 'Duration:' "$((END-START)) seconds" 'Logs:' "$LOGDIR"
    if (( FAILED )); then
        printf '\nFailed tests:\n'; printf '  %s\n' "${FAILED_TESTS[@]}"
    fi
    if (( PARTIAL )); then
        printf '\nTests reporting skipped checks:\n'; printf '  %s\n' "${PARTIAL_TESTS[@]}"
    fi
} | tee "$LOGDIR/summary.log" || exit 1
if (( FAILED || (STRICT && PARTIAL) )); then exit 1; fi
if (( PARTIAL )); then
    echo 'No failures, but some checks were skipped.'
else
    echo 'All test scripts completed successfully.'
fi
