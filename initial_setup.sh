#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=================================================="
echo " AI PLATFORM - DOCKER INITIAL SETUP"
echo "=================================================="
echo ""

cd "$SCRIPT_DIR"

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "Created .env from .env.example. Review credentials if needed before sharing this environment."
  echo ""
fi

set -a
. ./.env
set +a

source "$SCRIPT_DIR/setup/local-certs.sh"
source "$SCRIPT_DIR/setup/container-runtime.sh"

validate_local_cert_dir "$SCRIPT_DIR/certs"
resolve_compose_cmd
ensure_container_runtime_available

echo ">>> Starting docker stack with ${COMPOSE_CMD[*]}..."
"${COMPOSE_CMD[@]}" up -d --build
echo ""

echo "=================================================="
echo " INITIAL SETUP COMPLETE"
echo "=================================================="
echo ""
echo "Next steps:"
echo "  1. Review local config in .env"
echo "  2. Check the API health endpoint: http://localhost:${API_CORE_PORT:-8000}/health"
echo "  3. Open WebUI: http://localhost:${OPEN_WEBUI_HOST_PORT:-3000}"
echo "  4. See README.md for optional Docker profiles and service details."
echo ""
