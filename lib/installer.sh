#!/usr/bin/env bash

RESOLVED_IDS=()
RESOLVED_RECORDS=()
RESOLVED_PACKAGES=()
INSTALL_FAILURES=()
declare -A PREEXISTING_PACKAGES=()

append_unique() {
	local value="$1"
	shift
	local existing
	for existing in "$@"; do [[ "$existing" == "$value" ]] && return 0; done
	printf '%s\n' "$value"
}

resolve_targets() {
	local target record package method supported architectures
	RESOLVED_IDS=()
	RESOLVED_RECORDS=()
	RESOLVED_PACKAGES=()
	for target in "$@"; do
		[[ -n "$target" ]] || continue
		record="$(registry_find "$target" 2>/dev/null || true)"
		if [[ -z "$record" ]]; then
			printf '[UNSUPPORTED] Outil inconnu : %s\n' "$target" >&2
			INSTALL_FAILURES+=("$target")
			continue
		fi
		supported="$(registry_field "$record" 12)"
		architectures="$(registry_field "$record" 6)"
		method="$(registry_field "$record" 7)"
		package="$(registry_field "$record" 5)"
		if [[ "$supported" != true || "$method" == UNSUPPORTED || ",$architectures," != *",$ARCH,"* ]]; then
			printf '[UNSUPPORTED] %s n’est pas supporté sur %s/%s.\n' "$target" "$OS_ID" "$ARCH" >&2
			INSTALL_FAILURES+=("$target")
			continue
		fi
		if [[ "$method" != NATIVE ]]; then
			printf '[UNSUPPORTED] Méthode V1 non native pour %s : %s.\n' "$target" "$method" >&2
			INSTALL_FAILURES+=("$target")
			continue
		fi
		if [[ "$KALITOOLS_DRY_RUN" != true ]] && ! apt_is_installed "$package" && ! apt_package_available "$package"; then
			printf '[UNSUPPORTED] Paquet APT indisponible dans les sources configurées : %s (%s).\n' "$target" "$package" >&2
			INSTALL_FAILURES+=("$target")
			continue
		fi
		RESOLVED_IDS+=("$target")
		RESOLVED_RECORDS+=("$record")
		if ! printf '%s\n' "${RESOLVED_PACKAGES[@]}" | grep -Fxq -- "$package"; then
			RESOLVED_PACKAGES+=("$package")
		fi
	done
	((${#RESOLVED_IDS[@]} > 0))
}

resolve_profile() {
	local profile="$1" csv
	csv="$(profile_tools "$profile" 2>/dev/null || true)"
	[[ -n "$csv" ]] || {
		printf '[ERROR] Profil inconnu : %s. Profils : %s\n' "$profile" "$(registry_profiles | paste -sd ', ' -)" >&2
		return "$EXIT_ARGUMENT"
	}
	local -a profile_ids=()
	IFS=',' read -ra profile_ids <<<"$csv"
	resolve_targets "${profile_ids[@]}"
}

show_plan() {
	local record tool_id package installed version candidate
	printf '\nPlan d’installation (sources APT natives uniquement) :\n'
	for record in "${RESOLVED_RECORDS[@]}"; do
		tool_id="$(registry_field "$record" 1)"
		package="$(registry_field "$record" 5)"
		if apt_is_installed "$package"; then
			installed='déjà installé'
			version="$(apt_package_version "$package")"
		else
			installed='à installer'
			version='-'
		fi
		candidate="$(apt_candidate_version "$package")"
		printf '  %-12s paquet=%-14s état=%-16s version=%s candidat=%s\n' "$tool_id" "$package" "$installed" "$version" "${candidate:--}"
	done
	printf 'Paquets APT concernés : %s\n' "${RESOLVED_PACKAGES[*]}"
}

install_one_state() {
	local record="$1" package tool_id executable ownership version source
	tool_id="$(registry_field "$record" 1)"
	package="$(registry_field "$record" 5)"
	executable="$(registry_field "$record" 13)"
	if [[ "${PREEXISTING_PACKAGES[$package]:-false}" == true ]]; then
		ownership='system'
	else
		ownership='kalitools'
	fi
	version="$(apt_package_version "$package")"
	source="$(apt_package_source "$package")"
	state_record_install "$tool_id" "$package" "$version" "$source" "NATIVE" "$executable" "$ownership"
}

perform_install() {
	local package record tool_id
	if ((${#RESOLVED_PACKAGES[@]} == 0)); then
		printf '\nRapport : 0/%s installés, %s indisponibles.\n' "${#RESOLVED_IDS[@]}" "${#INSTALL_FAILURES[@]}"
		if ((${#INSTALL_FAILURES[@]} > 0)); then
			if ((${#RESOLVED_IDS[@]} == 0)); then return "$EXIT_UNSUPPORTED"; fi
			return "$EXIT_PARTIAL"
		fi
		printf '[ERROR] Aucun paquet installable n’a été résolu.\n' >&2
		return "$EXIT_UNSUPPORTED"
	fi
	if [[ "$KALITOOLS_DRY_RUN" == true ]]; then
		show_plan
		progress_event operation_start "${#RESOLVED_IDS[@]}"
		for record in "${RESOLVED_RECORDS[@]}"; do
			tool_id="$(registry_field "$record" 1)"
			progress_event tool_skip "$tool_id"
		done
		progress_event operation_finish
		report_init "simulation" "${RESOLVED_IDS[*]}"
		for record in "${RESOLVED_RECORDS[@]}"; do
			tool_id="$(registry_field "$record" 1)"
			package="$(registry_field "$record" 5)"
			if apt_is_installed "$package"; then
				report_record "already_present" "$tool_id"
			else
				report_record "skipped" "$tool_id"
			fi
		done
		for tool_id in "${INSTALL_FAILURES[@]}"; do
			report_record "unavailable" "$tool_id"
		done
		report_render_dryrun
		apt_simulate_install "${RESOLVED_PACKAGES[@]}" || return "$EXIT_GENERAL"
		printf '\nAucune modification effectuée (dry-run).\n'
		return 0
	fi
	check_privileges || return $?
	check_network || return $?
	check_disk || return $?
	PREEXISTING_PACKAGES=()
	for package in "${RESOLVED_PACKAGES[@]}"; do
		if apt_is_installed "$package"; then PREEXISTING_PACKAGES["$package"]=true; else PREEXISTING_PACKAGES["$package"]=false; fi
	done
	show_plan
	if [[ -t 0 && "$KALITOOLS_QUIET" != true ]]; then
		printf '\nContinuer l’installation ? [y/N] '
		local answer
		read -r answer
		[[ "$answer" =~ ^[YyOo]$ ]] || {
			printf 'Installation annulée.\n'
			return 0
		}
	fi
	log_msg INFO "Installing packages: ${RESOLVED_PACKAGES[*]}"
	if ! apt_install_packages "${RESOLVED_PACKAGES[@]}"; then
		printf '[ERROR] APT a signalé un échec. Les paquets déjà traités sont conservés dans l’état.\n' >&2
		log_operation install failed "apt_failure"
		return "$EXIT_GENERAL"
	fi
	local installed_count=0
	for record in "${RESOLVED_RECORDS[@]}"; do
		tool_id="$(registry_field "$record" 1)"
		package="$(registry_field "$record" 5)"
		if apt_is_installed "$package"; then
			install_one_state "$record"
			if [[ "${PREEXISTING_PACKAGES[$package]:-false}" == true ]]; then
				progress_event tool_skip "$tool_id"
				report_record "already_present" "$tool_id"
			else
				progress_event tool_success "$tool_id"
				report_record "success" "$tool_id"
			fi
			((installed_count += 1))
		else
			INSTALL_FAILURES+=("$tool_id")
			progress_event tool_failure "$tool_id"
			report_record "failed" "$tool_id"
			printf '[ERROR] Vérification échouée : %s.\n' "$tool_id" >&2
		fi
	done
	progress_event operation_finish
	log_operation install success "${installed_count}/${#RESOLVED_IDS[@]}"
	report_render
	if ((${#INSTALL_FAILURES[@]} > 0)); then return "$EXIT_PARTIAL"; fi
	return 0
}

install_targets() {
	INSTALL_FAILURES=()
	resolve_targets "$@" || true
	perform_install
}

install_profile() {
	INSTALL_FAILURES=()
	local profile="$1"
	local csv
	csv="$(profile_tools "$profile" 2>/dev/null || true)"
	[[ -n "$csv" ]] || {
		printf '[ERROR] Profil inconnu ou vide : %s\n' "$profile" >&2
		return "$EXIT_ARGUMENT"
	}
	local -a profile_ids=()
	IFS=',' read -ra profile_ids <<<"$csv"
	resolve_targets "${profile_ids[@]}" || true
	perform_install
}
