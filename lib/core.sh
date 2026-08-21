#!/usr/bin/env bash

# Fonctions communes et constantes de sortie.

KALITOOLS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KALITOOLS_VERSION="$(cat "$KALITOOLS_ROOT/VERSION" 2>/dev/null || printf 'dev')"
KALITOOLS_CONFIG_DIR="${KALITOOLS_CONFIG_DIR:-$KALITOOLS_ROOT/config}"
KALITOOLS_STATE_DIR="${KALITOOLS_STATE_DIR:-/var/lib/kalitools}"
KALITOOLS_LOG_DIR="${KALITOOLS_LOG_DIR:-$KALITOOLS_STATE_DIR/logs}"
KALITOOLS_LOCK_FILE="${KALITOOLS_LOCK_FILE:-/var/lock/kalitools.lock}"
KALITOOLS_DRY_RUN="${KALITOOLS_DRY_RUN:-false}"
KALITOOLS_VERBOSE="${KALITOOLS_VERBOSE:-false}"
KALITOOLS_QUIET="${KALITOOLS_QUIET:-false}"

readonly EXIT_OK=0
readonly EXIT_GENERAL=1
readonly EXIT_ARGUMENT=2
readonly EXIT_OS=3
readonly EXIT_PRIVILEGES=4
readonly EXIT_DEPENDENCY=5
readonly EXIT_NETWORK=6
readonly EXIT_PARTIAL=7
readonly EXIT_LOCK=8
readonly EXIT_SECURITY=9
readonly EXIT_UNSUPPORTED=10

log_msg() { :; }

fatal() {
    local code="$1"
    shift
    log_msg ERROR "$*"
    printf '[ERROR] %s\n' "$*" >&2
    exit "$code"
}

has_command() { command -v "$1" >/dev/null 2>&1; }

is_root() { [[ "$(id -u)" -eq 0 ]]; }

run_privileged() {
    if is_root; then
        "$@"
    elif has_command sudo; then
        sudo "$@"
    else
        return "$EXIT_PRIVILEGES"
    fi
}

print_kv() {
    printf '%-22s %s\n' "$1:" "$2"
}

trim() {
    local value="$1"
    value="${value##+([[:space:]])}"
    value="${value%%+([[:space:]])}"
    printf '%s' "$value"
}

# Bash extglob est activé pour trim().
shopt -s extglob
