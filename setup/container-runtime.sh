#!/usr/bin/env bash

docker_help_lists_compose() {
  docker --help 2>/dev/null | grep -qi '^  compose'
}

resolve_container_cmd() {
  if ! command -v docker >/dev/null 2>&1; then
    echo "ERROR: Docker is not installed."
    echo "Install Docker Desktop or Docker Engine and retry."
    exit 1
  fi

  CONTAINER_RUNTIME="docker"
  CONTAINER_CMD=(docker)
}

resolve_compose_cmd() {
  resolve_container_cmd

  if docker_help_lists_compose && docker compose version >/dev/null 2>&1; then
    COMPOSE_CMD=(docker compose)
    return 0
  fi

  if command -v docker-compose >/dev/null 2>&1; then
    COMPOSE_CMD=(docker-compose)
    return 0
  fi

  echo "ERROR: No Docker Compose entrypoint was found."
  echo "Install either the Docker Compose plugin or the docker-compose binary."
  exit 1
}

ensure_container_runtime_available() {
  if "${CONTAINER_CMD[@]}" info >/dev/null 2>&1; then
    return 0
  fi

  echo "ERROR: Docker is installed but unavailable."
  echo "Start Docker Desktop or the Docker service and retry."

  exit 1
}

container_exists() {
  local name="$1"
  "${CONTAINER_CMD[@]}" ps -a --format '{{.Names}}' | grep -qx "$name"
}

container_status() {
  local name="$1"
  "${CONTAINER_CMD[@]}" inspect "$name" --format '{{.State.Status}}' 2>/dev/null || true
}