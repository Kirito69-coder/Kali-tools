#!/usr/bin/env bash

verify_tool_record() {
    local record="$1"
    local tool_id package executable
    tool_id="$(registry_field "$record" 1)"
    package="$(registry_field "$record" 5)"
    executable="$(registry_field "$record" 13)"
    if ! apt_is_installed "$package"; then
        printf '%s|package_absent\n' "$tool_id"
        return 1
    fi
    if [[ -n "$executable" ]] && ! command -v "$executable" >/dev/null 2>&1; then
        printf '%s|executable_not_in_PATH\n' "$tool_id"
        return 1
    fi
    printf '%s|verified|%s|%s|%s\n' "$tool_id" "$(apt_package_version "$package")" "$(apt_package_source "$package")" "$(command -v "$executable" 2>/dev/null || true)"
}

verify_state() {
    local total=0 valid=0 record package executable status
    while IFS='|' read -r tool_id package version source method timestamp status ownership executable; do
        [[ -n "$tool_id" ]] || continue
        ((total += 1))
        if [[ "$status" == installed ]] && apt_is_installed "$package" && { [[ -z "$executable" ]] || command -v "$executable" >/dev/null 2>&1; }; then
            printf '[OK] %-12s version=%s source=%s\n' "$tool_id" "$(apt_package_version "$package")" "$source"
            ((valid += 1))
        else
            printf '[CHECK] %-12s état incohérent ou exécutable introuvable\n' "$tool_id"
        fi
    done < <(state_all)
    printf '\nÉtat vérifié : %s/%s outil(s) cohérent(s).\n' "$valid" "$total"
    [[ "$valid" -eq "$total" ]]
}
