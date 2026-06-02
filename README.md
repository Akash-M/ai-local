# AI Platform Docker Stack

This repository now uses a Docker-first developer stack. The Fedora VM bootstrap path has been replaced by Docker Compose services and optional Compose profiles, all configured from the same local `.env` file.

The default stack also includes a browser-facing index page at `http://localhost:8000/`, a local Opencode Web instance at `http://localhost:4090/`, and a local Ollama runtime at `http://localhost:11434/`.

Windows with WSL2 is a supported path. Run the repo from an Ubuntu shell inside WSL, keep Docker Desktop installed on Windows, and enable Docker Desktop WSL integration for that distro.

If your network injects a custom TLS certificate for outbound HTTPS, place the corresponding non-empty PEM `.crt` or `.pem` file in `certs/` before building. The image builds import any certificates in that directory into the container trust store, including the local Ollama image used for model pulls.

On macOS, you can export a locally trusted Zscaler certificate with:

```sh
security find-certificate -a -p -c 'Zscaler' /Library/Keychains/System.keychain > certs/zscaler.crt
```

## Quick Start

1. Create a local env file:

   ```sh
   cp .env.example .env
   ```

2. Start the core stack:

   ```sh
   bash initial_setup.sh
   ```

   The script auto-detects `docker compose` or `docker-compose`.

   Or run Compose directly:

   ```sh
   docker compose up -d --build
   ```

   If your machine has the standalone binary instead of the plugin:

   ```sh
   docker-compose up -d --build
   ```

3. Check the API:

   ```sh
   curl 'http://localhost:8000/health'
   ```

4. Pull the default Ollama model used by Opencode:

   ```sh
   docker-compose exec ollama ollama pull qwen2.5-coder:3b
   ```

5. Open the service index page in a browser:

   ```text
   http://localhost:8000/
   ```

## Optional Profiles

Start the RAG stack:

```sh
bash setup/08-rag-tools.sh
```

Or directly with Compose:

```sh
docker-compose --profile rag up -d --build searxng rag-toolbox
```

Start the optional browser UI for local AI:

```sh
bash setup/optional_local_ai.sh
```

Or directly with Compose:

```sh
docker-compose --profile local-ai up -d open-webui
```

The first Open WebUI start can take a few minutes because it performs one-time initialization and asset downloads.

## What Runs

| Service | Purpose |
| ------ | ------- |
| **postgres** | Relational database for platform state |
| **qdrant** | Vector store for embeddings and retrieval |
| **api-core** | FastAPI entrypoint that reads shared env-based config |
| **opencode-web** | Local Opencode Web UI running against this workspace |
| **ollama** | Default local model runtime used by Opencode Web |
| **searxng** | Optional self-hosted search service under the `rag` profile |
| **rag-toolbox** | Optional containerized parsing and scraping toolchain under the `rag` profile |
| **open-webui** | Optional browser UI for Ollama under the `local-ai` profile |

## Configuration

- `.env.example` is the committed template.
- `.env` is local-only and ignored by git.
- Database auth is configured once in `.env` through the `POSTGRES_*` variables and injected into containers through Compose.
- Current defaults are safe for local development and should be changed for any shared environment.
- The same `.env` file is used for the core stack and the optional Compose profiles.
- `OPENCODE_SERVER_PASSWORD` is optional; leave it empty for frictionless local access or set it if you want to protect the Opencode Web endpoint.
- `OPENCODE_MODEL` defaults to `ollama/qwen2.5-coder:3b` and `OPENCODE_OLLAMA_MODEL` controls the suggested Ollama pull target.
- Opencode Web is preconfigured for the local Ollama service and exposes the mounted user home at `/workspace/host-home` plus this repo at `/workspace/current-project` so users can browse folders and add projects.
- The optional `certs/` directory is for local-only CA files and is gitignored except for a placeholder file.

## Current Endpoints

- **API health**: `http://localhost:8000/health`
- **Service index**: `http://localhost:8000/`
- **API config**: `http://localhost:8000/config`
- **Services JSON**: `http://localhost:8000/api/services`
- **Opencode Web**: `http://localhost:4090`
- **Qdrant**: `http://localhost:6333`
- **PostgreSQL**: `postgresql://aiplatform:change-me@localhost:5432/aiplatform`
- **Ollama**: `http://localhost:11434`
- **SearXNG**: `http://localhost:8888`
- **Open WebUI**: `http://localhost:3000`

## Setup Scripts

- `setup/00-check-prereqs.sh` checks Docker, Compose, and local cert files.
- `setup/04-docker.sh` verifies that Docker and Compose are installed and reachable.
- `setup/05-python-packages.sh` builds the base Python image instead of installing host packages.
- `setup/06-workspace.sh` seeds `.env` and the local `certs/` directory.
- `setup/07-docker-containers.sh` starts the core Docker services.
- `setup/08-rag-tools.sh` starts the optional `rag` profile.
- `setup/optional_local_ai.sh` starts the optional Open WebUI service.

## Notes

- The legacy Fedora-specific host bootstrap steps have been removed from the supported path.
- The Docker-specific helper supports `docker compose` and `docker-compose`.
- Optional services are isolated behind Compose profiles so the default onboarding path stays minimal.
- The `rag` profile stays optional, while Ollama is part of the default stack because Opencode Web is configured to use it.
- On Windows, prefer cloning the repo inside the WSL filesystem (for example under `~/workspace`) instead of `/mnt/c/...` to avoid slow bind mounts.
- If your projects live outside your home directory, add extra bind mounts to `opencode-web` in `compose.yaml` so the browser UI can see them.
