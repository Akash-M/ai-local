#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "=================================================="
echo " 06 - WORKSPACE LAYOUT"
echo "=================================================="

mkdir -p "$REPO_DIR/certs"

if [[ ! -f "$REPO_DIR/certs/.gitkeep" ]]; then
  touch "$REPO_DIR/certs/.gitkeep"
fi

if [[ ! -f "$REPO_DIR/.env" ]]; then
  cp "$REPO_DIR/.env.example" "$REPO_DIR/.env"
  echo "Created .env from .env.example."
else
  echo ".env already exists, leaving it unchanged."
fi

echo ""
echo "The Docker-first repository layout is already present in this checkout."
echo "No extra host workspace scaffolding is required."
