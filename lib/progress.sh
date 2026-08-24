#!/usr/bin/env bash

# Progress reporting for KaliTools operations.
# No APT logic — receives events and renders output.

PROGRESS_TOTAL=0
PROGRESS_CURRENT=0
PROGRESS_LABEL=""
PROGRESS_ENABLED=true
PROGRESS_IS_TTY=false

progress_init() {
	local total="$1"
	local label="${2:-}"
	PROGRESS_TOTAL="$total"
	PROGRESS_CURRENT=0
	PROGRESS_LABEL="$label"
	if [[ "$PROGRESS_ENABLED" == true ]] && [[ -t 1 ]]; then
		PROGRESS_IS_TTY=true
	else
		PROGRESS_IS_TTY=false
	fi
}

progress_render() {
	local percent label_text
	percent=$((PROGRESS_CURRENT * 100 / PROGRESS_TOTAL))
	label_text="${1:-}"
	if [[ "$PROGRESS_IS_TTY" == true ]]; then
		local filled empty bar
		filled=$((percent / 5))
		empty=$((20 - filled))
		bar=""
		local i
		for ((i = 0; i < filled; i++)); do bar+="#"; done
		for ((i = 0; i < empty; i++)); do bar+="-"; done
		printf '\r[%s] %3d%%  %-40s' "$bar" "$percent" "$label_text" >&2
	else
		if [[ -n "$label_text" ]]; then
			printf '[%3d%%] %s\n' "$percent" "$label_text" >&2
		fi
	fi
}

progress_finish_line() {
	if [[ "$PROGRESS_IS_TTY" == true ]]; then
		printf '\r%*s\r' 70 '' >&2
	fi
}

progress_event() {
	local event="$1"
	local detail="${2:-}"
	case "$event" in
	operation_start)
		PROGRESS_TOTAL="${detail:-0}"
		PROGRESS_CURRENT=0
		PROGRESS_LABEL=""
		;;
	tool_start)
		progress_render "$detail"
		;;
	tool_skip)
		((PROGRESS_CURRENT += 1))
		if [[ "$PROGRESS_IS_TTY" == true ]]; then
			progress_render "$detail"
			progress_finish_line
		else
			printf '[%3d%%] %s (déjà présent)\n' "$((PROGRESS_CURRENT * 100 / PROGRESS_TOTAL))" "$detail" >&2
		fi
		;;
	tool_success)
		((PROGRESS_CURRENT += 1))
		if [[ "$PROGRESS_IS_TTY" == true ]]; then
			progress_render "$detail"
			progress_finish_line
		else
			printf '[%3d%%] %s (terminé)\n' "$((PROGRESS_CURRENT * 100 / PROGRESS_TOTAL))" "$detail" >&2
		fi
		;;
	tool_failure)
		((PROGRESS_CURRENT += 1))
		if [[ "$PROGRESS_IS_TTY" == true ]]; then
			progress_render "$detail"
			progress_finish_line
		else
			printf '[%3d%%] %s (échec)\n' "$((PROGRESS_CURRENT * 100 / PROGRESS_TOTAL))" "$detail" >&2
		fi
		;;
	operation_finish)
		if [[ "$PROGRESS_IS_TTY" == true ]]; then
			printf '\r[%s] %3d%%  %s terminé.\n' "$(printf '%20s' '' | tr ' ' '#')" 100 "${PROGRESS_LABEL:-Opération}" >&2
		fi
		;;
	esac
}

progress_disable() { PROGRESS_ENABLED=false; }
progress_enable() { PROGRESS_ENABLED=true; }
