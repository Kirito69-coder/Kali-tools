#!/usr/bin/env bats

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  CLI="$ROOT/bin/kalitools"
}

test "help affiche les commandes principales" {
  run "$CLI" --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"install --profile PROFILE"* ]]
}

test "list filtre la catégorie network" {
  run "$CLI" list --category network
  [ "$status" -eq 0 ]
  [[ "$output" == *"nmap"* ]]
  [[ "$output" != *"sqlmap"* ]]
}

test "dry-run ne tente pas une installation directe" {
  run "$CLI" install --dry-run nmap
  [ "$status" -eq 0 ] || [ "$status" -eq 1 ] || [ "$status" -eq 6 ]
  [[ "$output" == *"Plan d’installation"* ]] || [[ "$output" == *"Simulation"* ]]
}
