#!/usr/bin/env bash

check_dependencies() {
    local required=(bash awk sed grep find df id uname date mkdir rm mv cat touch sort paste head env dpkg apt-get apt-cache)
    local missing=()
    local command_name
    for command_name in "${required[@]}"; do
        has_command "$command_name" || missing+=("$command_name")
    done
    if ((${#missing[@]} > 0)); then
        printf '[ERROR] Dépendances manquantes : %s\n' "${missing[*]}" >&2
        return "$EXIT_DEPENDENCY"
    fi
    return 0
}

check_system_supported() {
    detect_os || {
        printf '[ERROR] Système non supporté. Cibles : Debian, Ubuntu et Linux Mint.\n' >&2
        return "$EXIT_OS"
    }
    architecture_supported || {
        printf '[ERROR] Architecture non supportée : %s. Cibles : amd64 et arm64.\n' "$ARCH" >&2
        return "$EXIT_OS"
    }
    return 0
}

check_apt() {
    has_command apt-get && has_command dpkg || {
        printf '[ERROR] APT/dpkg est requis.\n' >&2
        return "$EXIT_DEPENDENCY"
    }
    if ! dpkg --audit >/dev/null 2>&1; then
        printf '[ERROR] La base dpkg doit être réparée avant toute opération.\n' >&2
        return "$EXIT_GENERAL"
    fi
}

check_privileges() {
    is_root || has_command sudo || {
        printf '[ERROR] Privilèges insuffisants : root ou sudo est requis.\n' >&2
        return "$EXIT_PRIVILEGES"
    }
}

network_status() {
    if has_command getent && getent hosts deb.debian.org >/dev/null 2>&1; then
        printf 'available'
    elif has_command curl && curl -fsSI --max-time 4 https://deb.debian.org >/dev/null 2>&1; then
        printf 'available'
    else
        printf 'unavailable'
    fi
}

check_network() {
    local status
    status="$(network_status)"
    if [[ "$status" != available ]]; then
        printf '[NETWORK ERROR] Impossible de vérifier l’accès au réseau ou au dépôt configuré.\n' >&2
        return "$EXIT_NETWORK"
    fi
}

available_disk_kb() {
    df -Pk "$KALITOOLS_STATE_DIR" 2>/dev/null | awk 'NR==2 {print $4}'
}

check_disk() {
    local available="$(available_disk_kb)"
    [[ "$available" =~ ^[0-9]+$ ]] || return 0
    if ((available < 262144)); then
        printf '[ERROR] Espace disque insuffisant : moins de 256 MiB disponibles.\n' >&2
        return "$EXIT_GENERAL"
    fi
}

check_all_readonly() {
    check_dependencies || return $?
    check_system_supported || return $?
    check_apt || return $?
}
