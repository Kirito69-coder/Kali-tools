#!/usr/bin/env bash

logger_init() {
    if ! mkdir -p "$KALITOOLS_LOG_DIR" 2>/dev/null; then
        KALITOOLS_LOG_DIR="${TMPDIR:-/tmp}/kalitools-logs"
        mkdir -p "$KALITOOLS_LOG_DIR" || return 1
    fi
    KALITOOLS_LOG_FILE="${KALITOOLS_LOG_FILE:-$KALITOOLS_LOG_DIR/kalitools-$(date -u +%Y%m%d).log}"
    if ! touch "$KALITOOLS_LOG_FILE" 2>/dev/null; then
        KALITOOLS_LOG_DIR="${TMPDIR:-/tmp}/kalitools-logs"
        mkdir -p "$KALITOOLS_LOG_DIR" || return 1
        KALITOOLS_LOG_FILE="$KALITOOLS_LOG_DIR/kalitools-$(date -u +%Y%m%d).log"
        touch "$KALITOOLS_LOG_FILE" || return 1
    fi
}

log_msg() {
    local level="$1"
    shift
    local message="$*"
    local timestamp
    timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    if [[ -n "${KALITOOLS_LOG_FILE:-}" ]]; then
        printf '%s [%s] %s\n' "$timestamp" "$level" "$message" >>"$KALITOOLS_LOG_FILE" 2>/dev/null || true
    fi
    if [[ "$KALITOOLS_VERBOSE" == true && "$KALITOOLS_QUIET" != true ]]; then
        printf '[%s] %s\n' "$level" "$message" >&2
    fi
}

log_operation() {
    local operation="$1"
    local status="$2"
    local detail="${3:-}"
    log_msg OPERATION "operation=$operation status=$status detail=$detail"
}
