#!/usr/bin/env bash

STATE_FILE=""

state_init() {
    if ! mkdir -p "$KALITOOLS_STATE_DIR" 2>/dev/null; then
        KALITOOLS_STATE_DIR="${TMPDIR:-/tmp}/kalitools-state"
        mkdir -p "$KALITOOLS_STATE_DIR" || return 1
    fi
    STATE_FILE="${KALITOOLS_STATE_DIR}/installations"
    if ! touch "$STATE_FILE" 2>/dev/null; then
        KALITOOLS_STATE_DIR="${TMPDIR:-/tmp}/kalitools-state"
        mkdir -p "$KALITOOLS_STATE_DIR" || return 1
        STATE_FILE="${KALITOOLS_STATE_DIR}/installations"
        touch "$STATE_FILE" || return 1
    fi
}

# Format : tool_id|package|version_at_install|source|method|timestamp|status|ownership|executable
state_get() {
    local tool_id="$1"
    awk -F'|' -v id="$tool_id" '$1 == id {line=$0} END {if (line) print line}' "$STATE_FILE" 2>/dev/null
}

state_set() {
    local record="$1"
    local tool_id="${record%%|*}"
    local tmp="${STATE_FILE}.tmp.$$"
    awk -F'|' -v id="$tool_id" '$1 != id {print}' "$STATE_FILE" >"$tmp" 2>/dev/null || return 1
    printf '%s\n' "$record" >>"$tmp" || return 1
    mv -f -- "$tmp" "$STATE_FILE"
}

state_remove() {
    local tool_id="$1"
    local tmp="${STATE_FILE}.tmp.$$"
    awk -F'|' -v id="$tool_id" '$1 != id {print}' "$STATE_FILE" >"$tmp" 2>/dev/null || return 1
    mv -f -- "$tmp" "$STATE_FILE"
}

state_all() { awk 'NF' "$STATE_FILE" 2>/dev/null; }

state_owned_packages() {
    awk -F'|' '$8 == "kalitools" && $7 == "installed" {print $2}' "$STATE_FILE" 2>/dev/null | sort -u
}

state_record_install() {
    local tool_id="$1" package="$2" version="$3" source="$4" method="$5" executable="$6" ownership="$7"
    state_set "$tool_id|$package|$version|$source|$method|$(date -u +%Y-%m-%dT%H:%M:%SZ)|installed|$ownership|$executable"
}
