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
echo " 08 - RAG TOOLS (scraping, parsing, search)"
echo "=================================================="

echo "Building and starting the optional rag profile..."
"${COMPOSE_CMD[@]}" --profile rag up -d --build searxng rag-toolbox

echo ""
echo "=================================================="
echo " RAG TOOLS SETUP COMPLETE"
echo "=================================================="
echo ""
echo "rag-toolbox    - containerized parsing and scraping environment"
echo "SearXNG        - self-hosted search at http://localhost:${SEARXNG_HOST_PORT:-8888}"
echo ""
echo "Quick usage:"
echo "  ${COMPOSE_CMD[*]} exec rag-toolbox python"
echo "  curl http://localhost:${SEARXNG_HOST_PORT:-8888}/search?q=your+query\&format=json"
echo ""
echo "NOTE: The rag-toolbox image includes Playwright and parsing dependencies."
echo ""
