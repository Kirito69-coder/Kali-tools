#!/usr/bin/env bash

registry_find() {
    local tool_id="$1"
    awk -F'|' -v id="$tool_id" '$1 == id && $1 !~ /^#/ {print; found=1} END {exit found ? 0 : 1}' "$KALITOOLS_CONFIG_DIR/tools.conf"
}

registry_field() {
    local record="$1" field="$2"
    printf '%s\n' "$record" | awk -F'|' -v n="$field" '{print $n}'
}

registry_list() {
    local category="${1:-}"
    awk -F'|' -v cat="$category" '$1 !~ /^#/ && NF >= 13 && $12 == "true" && (cat == "" || $3 == cat) {print}' "$KALITOOLS_CONFIG_DIR/tools.conf"
}

profile_tools() {
    local profile="$1"
    awk -F'|' -v p="$profile" '$1 == p {print $2; found=1} END {exit found ? 0 : 1}' "$KALITOOLS_CONFIG_DIR/profiles.conf"
}

registry_profiles() { awk -F'|' '$1 !~ /^#/ && NF >= 1 {print $1}' "$KALITOOLS_CONFIG_DIR/profiles.conf"; }

registry_resolve_targets() {
    local target
    local targets=()
    for target in "$@"; do
        if [[ "$target" == *,* ]]; then
            local item
            IFS=',' read -ra items <<<"$target"
            for item in "${items[@]}"; do targets+=("$item"); done
        else
            targets+=("$target")
        fi
    done
    printf '%s\n' "${targets[@]}"
}
