#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

include_rag=0
include_local_ai=0

for arg in "$@"; do
	case "$arg" in
		--with-rag)
			include_rag=1
			;;
		--with-local-ai)
			include_local_ai=1
			;;
		*)
			echo "ERROR: Unsupported argument '$arg'."
			echo "Usage: bash setup/run-all.sh [--with-rag] [--with-local-ai]"
			exit 1
			;;
	esac
done

echo "=================================================="
echo " AI PLATFORM - FULL DOCKER SETUP"
echo "=================================================="
echo ""

echo ">>> [00] Prerequisite check..."
bash "$SCRIPT_DIR/00-check-prereqs.sh"
echo ""

echo ">>> [04] Container runtime..."
bash "$SCRIPT_DIR/04-docker.sh"
echo ""

echo ">>> [06] Workspace layout..."
bash "$SCRIPT_DIR/06-workspace.sh"
echo ""

echo ">>> [07] Core Docker services..."
bash "$REPO_DIR/initial_setup.sh"
echo ""

if (( include_rag )); then
	echo ">>> [08] RAG tools (parsing, scraping, search)..."
	bash "$SCRIPT_DIR/08-rag-tools.sh"
	echo ""
fi

if (( include_local_ai )); then
	echo ">>> [09] Local AI services..."
	bash "$SCRIPT_DIR/optional_local_ai.sh"
	echo ""
fi

echo "=================================================="
echo " SETUP COMPLETE"
echo "=================================================="
echo ""
echo "IMPORTANT REMINDERS:"
echo "  1. Core stack status: docker-compose ps"
echo "  2. Core API health:  curl http://localhost:${API_CORE_PORT:-8000}/health"
echo "  3. Optional RAG profile:      bash setup/08-rag-tools.sh"
echo "  4. Optional local AI profile: bash setup/optional_local_ai.sh"
echo "  5. Full optional run:         bash setup/run-all.sh --with-rag --with-local-ai"
echo ""
