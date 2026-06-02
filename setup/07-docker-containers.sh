#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/local-certs.sh"
source "$SCRIPT_DIR/container-runtime.sh"

cd "$REPO_DIR"

validate_local_cert_dir "$REPO_DIR/certs"
resolve_compose_cmd
ensure_container_runtime_available

echo "=================================================="
echo " 07 - DOCKER CONTAINERS"
echo "=================================================="

echo "Starting core services: postgres, qdrant, ollama, open-webui, api-core..."
"${COMPOSE_CMD[@]}" up -d --build postgres qdrant ollama open-webui api-core

echo ""
echo "Core Docker services are running."
echo ""
echo "Check status with: ${COMPOSE_CMD[*]} ps"
