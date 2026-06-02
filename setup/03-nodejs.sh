#!/usr/bin/env bash
set -euo pipefail

echo "=================================================="
echo " 03 - NODE.JS"
echo "=================================================="

echo "Node.js is not required on the host for the current Docker-first stack."
echo "If a future service needs Node.js, it should be added to a container image instead."
