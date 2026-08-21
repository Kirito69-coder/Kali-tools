#!/usr/bin/env bash

OS_ID=""
OS_NAME=""
OS_VERSION_ID=""
OS_LIKE=""
ARCH=""

_detect_os_release_value() {
    local key="$1"
    awk -F= -v wanted="$key" '$1 == wanted {gsub(/^"|"$/, "", $2); print $2; exit}' /etc/os-release 2>/dev/null
}

detect_os() {
    [[ -r /etc/os-release ]] || return "$EXIT_OS"
    OS_ID="$(_detect_os_release_value ID)"
    OS_NAME="$(_detect_os_release_value NAME)"
    OS_VERSION_ID="$(_detect_os_release_value VERSION_ID)"
    OS_LIKE="$(_detect_os_release_value ID_LIKE)"
    ARCH="$(dpkg --print-architecture 2>/dev/null || uname -m)"
    case "$OS_ID" in
        debian|ubuntu|linuxmint) return 0 ;;
        *) return "$EXIT_OS" ;;
    esac
}

os_supported() { [[ "$OS_ID" == debian || "$OS_ID" == ubuntu || "$OS_ID" == linuxmint ]]; }

architecture_supported() {
    [[ "$ARCH" == amd64 || "$ARCH" == arm64 ]];
}

os_label() {
    case "$OS_ID" in
        linuxmint) printf 'Linux Mint %s' "$OS_VERSION_ID" ;;
        *) printf '%s %s' "$OS_NAME" "$OS_VERSION_ID" ;;
    esac
}
