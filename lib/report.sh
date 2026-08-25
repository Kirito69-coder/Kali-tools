#!/usr/bin/env bash

# Structured operation reports for KaliTools.
# Collects results without modifying system state.

REPORT_DIR="${KALITOOLS_REPORT_DIR:-/var/lib/kalitools/reports}"
REPORT_FILE=""
REPORT_OPERATION=""
REPORT_TARGET=""
REPORT_START_TIME=""
REPORT_END_TIME=""
REPORT_COUNTS=""
declare -A REPORT_ITEMS=()

report_init() {
	local operation="$1" target="$2"
	REPORT_OPERATION="$operation"
	REPORT_TARGET="$target"
	REPORT_START_TIME="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
	declare -gA REPORT_ITEMS=()
	REPORT_COUNTS=$'success:0\nalready_present:0\nunavailable:0\nfailed:0\nskipped:0'
}

report_record() {
	local status="$1" tool_id="$2" detail="${3:-}"
	REPORT_ITEMS["$tool_id"]="$status"
	local current count
	current="$(report_get_count "$status")"
	count=$((current + 1))
	REPORT_COUNTS="$(printf '%s' "$REPORT_COUNTS" | sed "s/^${status}:[0-9]*$/${status}:${count}/")"
}

report_get_count() {
	local status="$1"
	printf '%s\n' "$REPORT_COUNTS" | awk -F: -v s="$status" '$1 == s {print $2; exit}'
}

report_render() {
	local count_success count_already count_unavailable count_failed count_skipped
	count_success="$(report_get_count success)"
	count_already="$(report_get_count already_present)"
	count_unavailable="$(report_get_count unavailable)"
	count_failed="$(report_get_count failed)"
	count_skipped="$(report_get_count skipped)"

	local total=$((count_success + count_already + count_unavailable + count_failed + count_skipped))

	REPORT_END_TIME="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

	local duration_str="00:00:00"
	if [[ -n "$REPORT_START_TIME" ]]; then
		local start_epoch end_epoch diff_seconds
		start_epoch="$(date -d "$REPORT_START_TIME" +%s 2>/dev/null || date -j -f "%Y-%m-%dT%H:%M:%SZ" "$REPORT_START_TIME" +%s 2>/dev/null || echo 0)"
		end_epoch="$(date -d "$REPORT_END_TIME" +%s 2>/dev/null || date -j -f "%Y-%m-%dT%H:%M:%SZ" "$REPORT_END_TIME" +%s 2>/dev/null || echo 0)"
		diff_seconds=$((end_epoch - start_epoch))
		if ((diff_seconds < 0)); then diff_seconds=0; fi
		duration_str="$(printf '%02d:%02d:%02d' $((diff_seconds / 3600)) $(((diff_seconds % 3600) / 60)) $((diff_seconds % 60)))"
	fi

	local state_label="terminé"
	if ((count_failed > 0 && count_success > 0)); then
		state_label="terminé avec avertissements"
	elif ((count_failed > 0 && count_success == 0)); then
		state_label="échoué"
	fi

	printf '\n'
	printf 'KaliTools — Rapport d''opération\n'
	printf '%s\n' '--------------------------------'
	printf '%-18s : %s\n' "Opération" "$REPORT_OPERATION"
	printf '%-18s : %s\n' "Cible" "$REPORT_TARGET"
	printf '%-18s : %s\n' "Durée" "$duration_str"
	printf '\n'
	printf '%-18s : %s\n' "Réussis" "${count_success:-0}"
	printf '%-18s : %s\n' "Déjà présents" "${count_already:-0}"
	printf '%-18s : %s\n' "Indisponibles" "${count_unavailable:-0}"
	printf '%-18s : %s\n' "Échecs" "${count_failed:-0}"
	printf '%-18s : %s\n' "Non modifiés" "${count_skipped:-0}"
	printf '\n'
	printf '%-18s : %s\n' "État" "$state_label"

	local report_file_path=""
	if mkdir -p "$REPORT_DIR" 2>/dev/null; then
		report_file_path="${REPORT_DIR}/${REPORT_START_TIME}-${REPORT_OPERATION}.log"
		_report_write_detail "$report_file_path"
		if [[ -f "$report_file_path" ]]; then
			printf '%-18s : %s\n' "Rapport détaillé" "$report_file_path"
		fi
	fi
	if [[ -n "${REPORT_FILE:-}" ]]; then
		_report_write_detail "$REPORT_FILE"
		if [[ -f "$REPORT_FILE" ]]; then
			printf '%-18s : %s\n' "Rapport exporté" "$REPORT_FILE"
		fi
	fi
	printf '\n'
}

_report_write_detail() {
	local path="$1"
	{
		printf 'KaliTools — Rapport détaillé\n'
		printf 'Opération: %s | Cible: %s\n' "$REPORT_OPERATION" "$REPORT_TARGET"
		printf 'Début: %s | Fin: %s\n\n' "$REPORT_START_TIME" "$REPORT_END_TIME"
		local tool_id status
		for tool_id in "${!REPORT_ITEMS[@]}"; do
			status="${REPORT_ITEMS[$tool_id]}"
			printf '  %-20s %s\n' "$status" "$tool_id"
		done
	} >"$path" 2>/dev/null || true
}

report_render_dryrun() {
	local count_success count_already count_skipped
	count_success="$(report_get_count success)"
	count_already="$(report_get_count already_present)"
	count_skipped="$(report_get_count skipped)"

	printf '\n'
	printf 'KaliTools — Rapport de simulation\n'
	printf '%s\n' '-----------------------------------'
	printf '%-18s : %s\n' "Opération" "$REPORT_OPERATION"
	printf '%-18s : %s\n' "Cible" "$REPORT_TARGET"
	printf '\n'
	printf '%-18s : %s\n' "À installer" "${count_success:-0}"
	printf '%-18s : %s\n' "Déjà présents" "${count_already:-0}"
	printf '%-18s : %s\n' "Simulés" "${count_skipped:-0}"
	printf '\n'
	printf '%-18s : %s\n' "État" "Simulation (aucune modification)"
	if [[ -n "${REPORT_FILE:-}" ]]; then
		{
			printf 'KaliTools — Rapport de simulation\n'
			printf 'Opération: %s | Cible: %s\n' "$REPORT_OPERATION" "$REPORT_TARGET"
			printf 'À installer: %s | Déjà présents: %s | Simulés: %s\n' \
				"${count_success:-0}" "${count_already:-0}" "${count_skipped:-0}"
			printf 'État: Simulation (aucune modification)\n'
		} >"$REPORT_FILE" 2>/dev/null || true
		if [[ -f "$REPORT_FILE" ]]; then
			printf '%-18s : %s\n' "Rapport exporté" "$REPORT_FILE"
		fi
	fi
	printf '\n'
}
