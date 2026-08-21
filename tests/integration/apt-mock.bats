#!/usr/bin/env bats

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  CLI="$ROOT/bin/kalitools"
  
  # Set temporary directories for isolation
  export KALITOOLS_STATE_DIR="$BATS_SUITE_TMPDIR/state"
  export KALITOOLS_LOG_DIR="$BATS_SUITE_TMPDIR/logs"
  export KALITOOLS_LOCK_FILE="$BATS_SUITE_TMPDIR/kalitools.lock"
  export KALITOOLS_CONFIG_DIR="$ROOT/config"
  
  mkdir -p "$KALITOOLS_STATE_DIR" "$KALITOOLS_LOG_DIR"
  
  # Create a bin folder for mocks
  MOCK_BIN="$BATS_SUITE_TMPDIR/mock_bin"
  mkdir -p "$MOCK_BIN"
  
  # Write fake apt-get
  cat <<'EOF' > "$MOCK_BIN/apt-get"
#!/usr/bin/env bash
if [[ "$*" == *"-s install"* || "$*" == *"install -s"* ]]; then
    echo "Inst nmap (7.92-1 [amd64])"
    echo "Conf nmap (7.92-1 [amd64])"
    exit 0
elif [[ "$*" == *"install"* ]]; then
    echo "Mock installation complete."
    exit 0
elif [[ "$*" == *"remove"* || "$*" == *"purge"* ]]; then
    echo "Mock removal complete."
    exit 0
else
    exit 0
fi
EOF
  chmod +x "$MOCK_BIN/apt-get"

  # Write fake apt-cache
  cat <<'EOF' > "$MOCK_BIN/apt-cache"
#!/usr/bin/env bash
if [[ "$*" == *"policy"* ]]; then
    echo "nmap:"
    echo "  Installed: (none)"
    echo "  Candidate: 7.92-1"
    exit 0
else
    exit 0
fi
EOF
  chmod +x "$MOCK_BIN/apt-cache"

  # Write fake dpkg
  cat <<'EOF' > "$MOCK_BIN/dpkg"
#!/usr/bin/env bash
if [[ "$1" == "--print-architecture" ]]; then
  printf 'amd64\n'
  exit 0
fi
exit 0
EOF
  chmod +x "$MOCK_BIN/dpkg"

  # Write fake dpkg-query
  cat <<'EOF' > "$MOCK_BIN/dpkg-query"
#!/usr/bin/env bash
if [[ "$*" == *"-W"* ]]; then
    if [[ "$*" == *"nmap"* ]]; then
        exit 1 # nmap is not installed
    fi
    exit 0
else
    exit 0
fi
EOF
  chmod +x "$MOCK_BIN/dpkg-query"

  # Add mock bin to the beginning of PATH
  export PATH="$MOCK_BIN:$PATH"
}

teardown() {
  rm -rf "$BATS_SUITE_TMPDIR"
}

@test "integration: dry-run install nmap avec APT mocké" {
  # Mock network check to be available
  network_status() { echo available; }
  export -f network_status
  
  run "$CLI" install nmap --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"Plan d’installation"* ]]
  [[ "$output" == *"Simulation"* ]]
}

@test "integration: double locking retourne le code de sortie 8" {
  # Acquire lock externally
  touch "$KALITOOLS_LOCK_FILE"
  
  run "$CLI" install nmap --dry-run
  [ "$status" -eq 8 ]
}
