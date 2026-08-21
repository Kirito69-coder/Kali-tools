#!/usr/bin/env bash

LOCK_HELD=false

lock_acquire() {
    local lock_dir
    lock_dir="$(dirname "$KALITOOLS_LOCK_FILE")"
    if ! mkdir -p "$lock_dir" 2>/dev/null; then
        KALITOOLS_LOCK_FILE="${TMPDIR:-/tmp}/kalitools.lock"
        lock_dir="$(dirname "$KALITOOLS_LOCK_FILE")"
        mkdir -p "$lock_dir" || return "$EXIT_GENERAL"
    fi
    if (set -o noclobber; printf '%s\n' "$$" >"$KALITOOLS_LOCK_FILE") 2>/dev/null; then
        LOCK_HELD=true
        trap lock_release EXIT INT TERM
        log_msg INFO "Execution lock acquired"
        return 0
    fi
    local owner
    owner="$(cat "$KALITOOLS_LOCK_FILE" 2>/dev/null || printf 'inconnu')"
    printf '[ERROR] Une autre opération KaliTools est actuellement en cours (PID %s).\n' "$owner" >&2
    return "$EXIT_LOCK"
}

lock_release() {
    if [[ "$LOCK_HELD" == true ]]; then
        rm -f -- "$KALITOOLS_LOCK_FILE"
        LOCK_HELD=false
        log_msg INFO "Execution lock released"
    fi
}
