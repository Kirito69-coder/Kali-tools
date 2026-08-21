#!/usr/bin/env bash

security_scan_sources() {
    local source_file
    local found_kali=false
    while IFS= read -r source_file; do
        [[ -f "$source_file" ]] || continue
        if grep -Eiq '(^|[[:space:]/])kali\.org([/:[:space:]]|$)' "$source_file" 2>/dev/null; then
            printf '[SECURITY] Dépôt Kali détecté dans %s. KaliTools ne l’ajoute ni ne le modifie.\n' "$source_file" >&2
            found_kali=true
        fi
    done < <(apt_sources_summary)
    [[ "$found_kali" == false ]]
}

security_check_install() {
    local source_file
    while IFS= read -r source_file; do
        [[ -f "$source_file" ]] || continue
        if grep -Eiq '(^|[[:space:]/])kali\.org([/:[:space:]]|$)' "$source_file" 2>/dev/null; then
            printf '[SECURITY ERROR] Un dépôt Kali est configuré : %s\n' "$source_file" >&2
            printf 'Retirez-le manuellement avant d’utiliser KaliTools afin d’éviter un système hybride.\n' >&2
            return "$EXIT_SECURITY"
        fi
    done < <(apt_sources_summary)
    return 0
}

security_check_tool() {
    local record="$1"
    local requires_kernel requires_service requires_root
    requires_kernel="$(registry_field "$record" 11)"
    requires_service="$(registry_field "$record" 10)"
    requires_root="$(registry_field "$record" 9)"
    if [[ "$requires_kernel" == true ]]; then
        printf '[SECURITY] Outil exclu : exigence kernel spéciale.\n' >&2
        return "$EXIT_UNSUPPORTED"
    fi
    if [[ "$requires_service" == true ]]; then
        printf '[NOTICE] Ce catalogue signale un service potentiel ; aucun service ne sera activé automatiquement.\n'
    fi
    if [[ "$requires_root" == true ]] && ! is_root && ! has_command sudo; then
        return "$EXIT_PRIVILEGES"
    fi
}
