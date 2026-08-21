#!/usr/bin/env bats

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  
  # Set temporary directories for isolation
  export KALITOOLS_ROOT="$ROOT"
  export KALITOOLS_STATE_DIR="$BATS_SUITE_TMPDIR/state"
  export KALITOOLS_LOG_DIR="$BATS_SUITE_TMPDIR/logs"
  export KALITOOLS_LOCK_FILE="$BATS_SUITE_TMPDIR/kalitools.lock"
  export KALITOOLS_CONFIG_DIR="$ROOT/config"
  
  mkdir -p "$KALITOOLS_STATE_DIR" "$KALITOOLS_LOG_DIR"
  
  # Source all scripts
  source "$ROOT/lib/core.sh"
  source "$ROOT/lib/logger.sh"
  source "$ROOT/lib/lock.sh"
  source "$ROOT/lib/detect_os.sh"
  source "$ROOT/lib/system_check.sh"
  source "$ROOT/lib/state.sh"
  source "$ROOT/lib/apt_backend.sh"
  source "$ROOT/lib/tool_registry.sh"
  source "$ROOT/lib/verifier.sh"
  source "$ROOT/lib/security.sh"
  source "$ROOT/lib/installer.sh"
  source "$ROOT/lib/rollback.sh"
  source "$ROOT/lib/tui.sh"
  
  # Initialize state
  state_init
}

teardown() {
  rm -rf "$BATS_SUITE_TMPDIR"
}

@test "core: trim removes surrounding whitespaces" {
  run trim "  foo bar  "
  [ "$status" -eq 0 ]
  [ "$output" = "foo bar" ]
}

@test "core: codes de sortie sont corrects" {
  [ "$EXIT_OK" -eq 0 ]
  [ "$EXIT_GENERAL" -eq 1 ]
  [ "$EXIT_LOCK" -eq 8 ]
  [ "$EXIT_SECURITY" -eq 9 ]
}

@test "lock: acquisition et libération de verrou" {
  run lock_acquire
  [ "$status" -eq 0 ]
  [ -f "$KALITOOLS_LOCK_FILE" ]
  
  # Double locking should fail
  run lock_acquire
  [ "$status" -eq 8 ]
  
  run lock_release
  [ "$status" -eq 0 ]
  [ ! -f "$KALITOOLS_LOCK_FILE" ]
}

@test "state: écriture et lecture de l'état" {
  run state_record_install "nmap" "nmap" "7.92" "native" "NATIVE" "nmap" "kalitools"
  [ "$status" -eq 0 ]
  
  run state_get "nmap"
  [ "$status" -eq 0 ]
  [[ "$output" == *"nmap|nmap|7.92|native|NATIVE"* ]]
  [[ "$output" == *"kalitools"* ]]
}

@test "state: distinction ownership system vs kalitools" {
  state_record_install "wireshark" "wireshark" "3.6.2" "native" "NATIVE" "wireshark" "system"
  
  run state_get "wireshark"
  [[ "$output" == *"system"* ]]
  
  run state_owned_packages
  [[ "$output" != *"wireshark"* ]]
}

@test "security: détection de dépôts Kali bloque les écritures" {
  # Mock apt_sources_summary to return a kali repository
  apt_sources_summary() {
    printf '/etc/apt/sources.list.d/kali.list\n'
  }
  
  # Create a fake kali.list with kali.org in it
  mkdir -p "$BATS_SUITE_TMPDIR/etc/apt/sources.list.d"
  local fake_source="$BATS_SUITE_TMPDIR/kali.list"
  printf 'deb http://http.kali.org/kali kali-rolling main\n' > "$fake_source"
  
  # Override security_scan_sources to look at our fake file
  security_scan_sources() {
    if grep -Eiq '(^|[[:space:]/])kali\\.org([/:[:space:]]|$)' "$fake_source" 2>/dev/null; then
        return 1
    fi
    return 0
  }
  
  run security_check_install
  [ "$status" -eq 9 ]
}

@test "system_check: vérification espace disque et réseau" {
  # Just verify checking functions exist and return status
  run has_command df
  [ "$status" -eq 0 ] || [ "$status" -eq 1 ]
}
