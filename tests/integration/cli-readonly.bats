#!/usr/bin/env bats

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  CLI="$ROOT/bin/kalitools"
  
  # Set temporary directories for isolation
  export KALITOOLS_STATE_DIR="$BATS_SUITE_TMPDIR/state"
  export KALITOOLS_LOG_DIR="$BATS_SUITE_TMPDIR/logs"
  export KALITOOLS_LOCK_FILE="$BATS_SUITE_TMPDIR/kalitools.lock"
  
  mkdir -p "$KALITOOLS_STATE_DIR" "$KALITOOLS_LOG_DIR"
}

teardown() {
  rm -rf "$BATS_SUITE_TMPDIR"
}

@test "cli: check affiche les infos du système" {
  run "$CLI" check
  [ "$status" -eq 0 ]
  [[ "$output" == *"Système:"* ]]
  [[ "$output" == *"Identifiant OS:"* ]]
  [[ "$output" == *"Architecture:"* ]]
}

@test "cli: list affiche le catalogue d'outils" {
  run "$CLI" list
  [ "$status" -eq 0 ]
  [[ "$output" == *"nmap"* ]]
  [[ "$output" == *"wireshark"* ]]
}

@test "cli: status affiche l'état d'installation" {
  run "$CLI" status
  [ "$status" -eq 0 ]
  [[ "$output" == *"Aucun outil suivi"* ]] || [[ "$output" == *"Outil"* ]]
}

@test "cli: verify s'exécute avec succès" {
  run "$CLI" verify
  [ "$status" -eq 0 ]
}

@test "cli: tui en mode non-interactif échoue proprement" {
  # Redirection from /dev/null should cause tui to fail with EXIT_ARGUMENT (code 2)
  run "$CLI" tui </dev/null
  [ "$status" -eq 2 ]
  [[ "$output" == *"[ERROR] Un terminal interactif est requis"* ]]
}
