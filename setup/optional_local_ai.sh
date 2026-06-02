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
echo "Open WebUI is part of the default stack now."
echo "Use this helper only if you want to recreate that UI by itself."
echo ""

echo "Starting Open WebUI..."
"${COMPOSE_CMD[@]}" up -d open-webui

echo ""
echo "=================================================="
echo " LOCAL AI SETUP COMPLETE"
echo "=================================================="
echo ""
echo "  Ollama API:  http://localhost:${OLLAMA_HOST_PORT:-11434}"
echo "  Open WebUI:  http://localhost:${OPEN_WEBUI_HOST_PORT:-3000}"
echo ""
echo "  Pull a model:  ${COMPOSE_CMD[*]} exec ollama ollama pull ${OPEN_WEBUI_DEFAULT_MODEL:-qwen2.5-coder:0.5b}"
echo ""
