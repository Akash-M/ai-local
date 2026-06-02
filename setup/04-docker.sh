#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/container-runtime.sh"

resolve_compose_cmd
ensure_container_runtime_available

echo "=================================================="
echo " 04 - DOCKER"
echo "=================================================="

echo "Docker is available: $(docker --version)"
echo "Compose entrypoint: ${COMPOSE_CMD[*]}"
echo "Docker runtime check passed."
