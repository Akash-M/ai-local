#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/local-certs.sh"

pass=0
fail=0

check() {
  local label="$1"
  shift
  if "$@" &>/dev/null; then
    echo "  [OK]   $label"
    ((++pass))
  else
    echo "  [FAIL] $label"
    ((++fail))
  fi
}

echo "=================================================="
echo " PREREQUISITE CHECK"
echo "=================================================="
echo ""

compose_available() {
  docker compose version >/dev/null 2>&1 || command -v docker-compose >/dev/null 2>&1
}

echo "--- Docker & Compose ---"
check "docker CLI"                command -v docker
check "docker daemon"             docker info
check "docker compose or docker-compose" compose_available
check "Internet connectivity"     curl -s --max-time 5 https://pypi.org/simple/

echo ""
echo "--- Repository Files ---"
check ".env.example present"      test -f "$REPO_DIR/.env.example"
check "compose.yaml present"      test -f "$REPO_DIR/compose.yaml"
check "local certificates valid"  validate_local_cert_dir "$REPO_DIR/certs"

echo ""
echo "--- Summary ---"
echo "  Passed: $pass"
echo "  Failed: $fail"
echo ""
if (( fail > 0 )); then
  echo "WARNING: Some prerequisites are missing."
  echo "Install Docker/Compose or fix the local cert files before starting the stack."
  echo ""
fi
