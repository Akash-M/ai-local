#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/container-runtime.sh"

cd "$REPO_DIR"

if [[ -f .env ]]; then
	set -a
	. ./.env
	set +a
fi

resolve_compose_cmd
ensure_container_runtime_available

echo "=================================================="
echo " OPTIONAL - LOCAL AI WEB UI"
echo "=================================================="
echo ""
echo "This script is OPTIONAL. Only run it on machines"
echo "with enough disk space for additional container images."
echo ""

echo "Starting Open WebUI..."
"${COMPOSE_CMD[@]}" --profile local-ai up -d open-webui

echo ""
echo "=================================================="
echo " LOCAL AI SETUP COMPLETE"
echo "=================================================="
echo ""
echo "  Ollama API:  http://localhost:${OLLAMA_HOST_PORT:-11434}"
echo "  Open WebUI:  http://localhost:${OPEN_WEBUI_HOST_PORT:-3000}"
echo ""
echo "  Pull a model:  ${COMPOSE_CMD[*]} exec ollama ollama pull ${OPENCODE_OLLAMA_MODEL:-qwen2.5-coder:3b}"
echo ""
