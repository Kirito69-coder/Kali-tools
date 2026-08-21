#!/usr/bin/env bash

remove_tool() {
    local tool_id="$1" record package ownership
    record="$(state_get "$tool_id")"
    [[ -n "$record" ]] || { printf '[ERROR] Aucun état KaliTools pour : %s\n' "$tool_id" >&2; return "$EXIT_UNSUPPORTED"; }
    package="$(printf '%s\n' "$record" | awk -F'|' '{print $2}')"
    ownership="$(printf '%s\n' "$record" | awk -F'|' '{print $8}')"
    if [[ "$ownership" != kalitools ]]; then
        printf '[SAFE] %s/%s appartenait déjà au système ; il est conservé.\n' "$tool_id" "$package"
        state_remove "$tool_id"
        return 0
    fi
    if [[ "$KALITOOLS_DRY_RUN" != true ]]; then
        check_privileges || return $?
    fi
    if ! apt_is_installed "$package"; then
        state_remove "$tool_id"
        printf '[OK] %s était déjà absent.\n' "$tool_id"
        return 0
    fi
    if [[ "$KALITOOLS_DRY_RUN" == true ]]; then
        printf '[DRY-RUN] Suppression candidate : %s (%s).\n' "$tool_id" "$package"
        return 0
    fi
    printf 'Supprimer %s (%s) ? [y/N] ' "$tool_id" "$package"
    if [[ "$KALITOOLS_QUIET" == true ]]; then
        printf 'y\n'
    else
        local answer
        read -r answer
        [[ "$answer" =~ ^[YyOo]$ ]] || { printf 'Suppression annulée.\n'; return 0; }
    fi
    if apt_remove_package "$package"; then
        state_remove "$tool_id"
        log_operation remove success "$tool_id"
        printf '[OK] %s supprimé ; les configurations utilisateur n’ont pas été touchées.\n' "$tool_id"
    else
        log_operation remove failed "$tool_id"
        return "$EXIT_GENERAL"
    fi
}
