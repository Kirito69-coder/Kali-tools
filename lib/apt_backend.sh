#!/usr/bin/env bash

apt_is_installed() {
    local package="$1"
    [[ "$(dpkg-query -W -f='${Status}' -- "$package" 2>/dev/null)" == 'install ok installed' ]]
}

apt_package_version() {
    dpkg-query -W -f='${Version}' -- "$1" 2>/dev/null || true
}

apt_package_source() {
    local package="$1"
    local source
    source="$(apt-cache policy -- "$package" 2>/dev/null | awk '/^[[:space:]]+[0-9].*http|^[[:space:]]+[0-9].*file/ {print $2; exit}')"
    [[ -n "$source" ]] && printf '%s' "$source" || printf 'APT sources natives'
}

apt_candidate_version() {
    apt-cache policy -- "$1" 2>/dev/null | awk '/Candidate:/ {print $2; exit}'
}

apt_package_available() {
    local candidate
    candidate="$(apt_candidate_version "$1")"
    [[ -n "$candidate" && "$candidate" != '(none)' ]]
}

apt_estimate_size_kb() {
    apt-cache show -- "$1" 2>/dev/null | awk -F': ' '/^Installed-Size:/ {sum += $2} END {print sum + 0}'
}

apt_simulate_install() {
    local packages=("$@")
    apt-get -s --no-install-recommends install -- "${packages[@]}"
}

apt_install_packages() {
    local packages=("$@")
    run_privileged env DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -y -- "${packages[@]}"
}

apt_upgrade_package() {
    run_privileged env DEBIAN_FRONTEND=noninteractive apt-get install --only-upgrade --no-install-recommends -y -- "$1"
}

apt_remove_package() {
    run_privileged env DEBIAN_FRONTEND=noninteractive apt-get remove -y -- "$1"
}

apt_sources_summary() {
    local files=()
    [[ -f /etc/apt/sources.list ]] && files+=(/etc/apt/sources.list)
    if [[ -d /etc/apt/sources.list.d ]]; then
        while IFS= read -r -d '' file; do files+=("$file"); done < <(find /etc/apt/sources.list.d -maxdepth 1 -type f \( -name '*.list' -o -name '*.sources' \) -print0 2>/dev/null)
    fi
    if ((${#files[@]} == 0)); then
        printf 'Aucune source APT lisible détectée\n'
    else
        printf '%s\n' "${files[@]}"
    fi
}
