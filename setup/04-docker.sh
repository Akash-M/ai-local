#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/container-runtime.sh"

resolve_compose_cmd
ensure_container_runtime_available

daemon_mem_bytes="$(docker info --format '{{.MemTotal}}' 2>/dev/null || echo 0)"
required_ollama_mem_bytes=$((6 * 1024 * 1024 * 1024))

echo "=================================================="
echo " 04 - DOCKER"
echo "=================================================="

echo "Docker is available: $(docker --version)"
echo "Compose entrypoint: ${COMPOSE_CMD[*]}"
if [[ "$daemon_mem_bytes" =~ ^[0-9]+$ ]] && (( daemon_mem_bytes > 0 )); then
	echo "Docker daemon memory: $((daemon_mem_bytes / 1024 / 1024 / 1024)) GiB"
	if (( daemon_mem_bytes < required_ollama_mem_bytes )); then
		echo "WARNING: Docker has less than 6 GiB assigned, so Ollama may still fail to load local models."
	fi
fi
echo "Docker runtime check passed."
