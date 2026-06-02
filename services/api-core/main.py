import os
import socket
from datetime import datetime, timezone
from html import escape
from urllib.error import HTTPError, URLError
from urllib.request import urlopen

from fastapi import FastAPI
from fastapi.responses import HTMLResponse

app = FastAPI(title="AI Platform Core", version="0.1.0")

DNS_MISSING_MARKERS = (
        "name or service not known",
        "nodename nor servname provided",
        "temporary failure in name resolution",
)

CONNECTION_REFUSED_MARKERS = (
        "connection refused",
)


def database_url() -> str:
        configured_url = os.getenv("DATABASE_URL")
        if configured_url:
                return configured_url

        user = os.getenv("POSTGRES_USER", "aiplatform")
        password = os.getenv("POSTGRES_PASSWORD", "change-me")
        host = os.getenv("POSTGRES_HOST", "postgres")
        port = os.getenv("POSTGRES_CONTAINER_PORT", "5432")
        name = os.getenv("POSTGRES_DB", "aiplatform")
        return f"postgresql://{user}:{password}@{host}:{port}/{name}"


def env_int(name: str, default: int) -> int:
        try:
                return int(os.getenv(name, str(default)))
        except ValueError:
                return default


def is_dns_missing(detail: str) -> bool:
        lowered = detail.lower()
        return any(marker in lowered for marker in DNS_MISSING_MARKERS)


def is_connection_refused(detail: str) -> bool:
        lowered = detail.lower()
        return any(marker in lowered for marker in CONNECTION_REFUSED_MARKERS)


def http_check(url: str, timeout: float = 2.0) -> tuple[str, str]:
        try:
                with urlopen(url, timeout=timeout) as response:
                        return "up", f"HTTP {response.status}"
        except HTTPError as error:
                return "up", f"HTTP {error.code}"
        except URLError as error:
                return "down", str(error.reason)
        except Exception as error:  # pragma: no cover - defensive fallback for dashboard checks
                return "down", str(error)


def optional_http_check(url: str, timeout: float = 2.0) -> tuple[str, str]:
        status, detail = http_check(url, timeout)
        if status == "down" and is_dns_missing(detail):
                return "not started", "profile not started"
        if status == "down" and is_connection_refused(detail):
                return "starting", "service is starting"
        return status, detail


def tcp_check(host: str, port: int, timeout: float = 1.5) -> tuple[str, str]:
        try:
                with socket.create_connection((host, port), timeout=timeout):
                        return "up", f"TCP {port}"
        except OSError as error:
                return "down", str(error)


def optional_dns_check(host: str) -> tuple[str, str]:
        try:
                socket.gethostbyname(host)
                return "up", "reachable on Compose network"
        except OSError as error:
                detail = str(error)
                if is_dns_missing(detail):
                        return "not started", "profile not started"
                return "down", detail


def build_service(
        *,
        name: str,
        category: str,
        description: str,
        link: str | None,
        detail: str,
        check: tuple[str, str],
) -> dict[str, str | None]:
        return {
                "name": name,
                "category": category,
                "description": description,
                "link": link,
                "detail": detail,
                "status": check[0],
                "status_detail": check[1],
        }


def service_catalog() -> list[dict[str, str | None]]:
        api_host_port = env_int("API_CORE_PORT", 8000)
        opencode_host_port = env_int("OPENCODE_HOST_PORT", 4090)
        postgres_host_port = env_int("POSTGRES_HOST_PORT", 5432)
        qdrant_host_port = env_int("QDRANT_HOST_PORT", 6333)
        searxng_host_port = env_int("SEARXNG_HOST_PORT", 8888)
        ollama_host_port = env_int("OLLAMA_HOST_PORT", 11434)
        open_webui_host_port = env_int("OPEN_WEBUI_HOST_PORT", 3000)
        postgres_user = os.getenv("POSTGRES_USER", "aiplatform")
        postgres_db = os.getenv("POSTGRES_DB", "aiplatform")
        opencode_password = os.getenv("OPENCODE_SERVER_PASSWORD", "")
        ollama_model = os.getenv("OPENCODE_OLLAMA_MODEL", "qwen2.5-coder:3b")

        return [
                build_service(
                        name="API Core",
                        category="Core",
                        description="Dashboard, health endpoints, and local platform overview.",
                        link=f"http://localhost:{api_host_port}/",
                        detail="Built into this FastAPI service.",
                        check=http_check("http://127.0.0.1:8000/health"),
                ),
                build_service(
                        name="OpenCode Web",
                        category="Core",
                        description="Browser-based Opencode UI with the mounted home directory and current workspace available.",
                        link=f"http://localhost:{opencode_host_port}/",
                        detail=(
                                "Browse /workspace/host-home for your user files and /workspace/current-project for this repo. Local auth is disabled by default."
                                if not opencode_password
                                else "Browse /workspace/host-home for your user files and /workspace/current-project for this repo. Protected by OPENCODE_SERVER_PASSWORD."
                        ),
                        check=http_check("http://opencode-web:4090/config/providers", timeout=5.0),
                ),
                build_service(
                        name="Qdrant",
                        category="Core",
                        description="Vector database for embeddings and retrieval experiments.",
                        link=f"http://localhost:{qdrant_host_port}/",
                        detail="Ready for vector collections and similarity search.",
                        check=http_check("http://qdrant:6333"),
                ),
                build_service(
                        name="PostgreSQL",
                        category="Core",
                        description="Relational database for application state and metadata.",
                        link=None,
                        detail=f"Connect on localhost:{postgres_host_port} with user '{postgres_user}' to database '{postgres_db}'.",
                        check=tcp_check("postgres", 5432),
                ),
                build_service(
                        name="Ollama",
                        category="Core",
                        description="Local model runtime used by Opencode Web.",
                        link=f"http://localhost:{ollama_host_port}/",
                        detail=f"Pull the default model with `docker-compose exec ollama ollama pull {ollama_model}`.",
                        check=http_check("http://ollama:11434/api/tags"),
                ),
                build_service(
                        name="SearXNG",
                        category="RAG Profile",
                        description="Optional metasearch service for retrieval workflows.",
                        link=f"http://localhost:{searxng_host_port}/",
                        detail="Start with `bash setup/08-rag-tools.sh` or the `rag` Compose profile.",
                        check=optional_http_check("http://searxng:8080"),
                ),
                build_service(
                        name="RAG Toolbox",
                        category="RAG Profile",
                        description="Containerized scraping and parsing environment with Playwright and document tooling.",
                        link=None,
                        detail="Use `docker-compose exec rag-toolbox python` after starting the `rag` profile.",
                        check=optional_dns_check("rag-toolbox"),
                ),
                build_service(
                        name="Open WebUI",
                        category="Local AI Profile",
                        description="Optional browser UI for local LLM interactions through Ollama.",
                        link=f"http://localhost:{open_webui_host_port}/",
                        detail="Start with `bash setup/optional_local_ai.sh` if you want a second local AI UI. First launch can take a few minutes while it initializes.",
                        check=optional_http_check("http://open-webui:8080"),
                ),
        ]


def dashboard_html() -> str:
        opencode_host_port = env_int("OPENCODE_HOST_PORT", 4090)
        rows: list[str] = []

        for service in service_catalog():
                status = str(service["status"])
                status_class = f"status-{status.replace(' ', '-')}"
                link = service.get("link")
                action = (
                        f'<a href="{escape(str(link))}" target="_blank" rel="noreferrer">open</a>'
                        if link
                        else "-"
                )
                rows.append(
                        f"""
                        <tr>
                          <td>{escape(str(service['category']))}</td>
                          <td>{escape(str(service['name']))}</td>
                          <td class="{status_class}">{escape(status)}</td>
                          <td>{escape(str(service['status_detail']))}</td>
                          <td>{action}</td>
                          <td>{escape(str(service['detail']))}</td>
                        </tr>
                        """
                )

        generated_at = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
        return f"""
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>AI Platform Services</title>
  <style>
        body {{
          font-family: Arial, sans-serif;
          max-width: 980px;
          margin: 24px auto;
          padding: 0 16px 32px;
          line-height: 1.4;
          color: #222;
        }}
        h1 {{
          margin: 0 0 8px;
          font-size: 28px;
        }}
        p {{
          margin: 0 0 12px;
        }}
        .links {{
          margin-bottom: 16px;
        }}
        .links a {{
          margin-right: 12px;
        }}
        table {{
          width: 100%;
          border-collapse: collapse;
        }}
        th, td {{
          border: 1px solid #d8d8d8;
          padding: 8px;
          text-align: left;
          vertical-align: top;
          font-size: 14px;
        }}
        th {{
          background: #f3f3f3;
        }}
        .status-up {{
          color: #0a6b2d;
          font-weight: 600;
        }}
        .status-down {{
          color: #a33;
          font-weight: 600;
        }}
        .status-not-started {{
          color: #8a6d1d;
          font-weight: 600;
        }}
  </style>
</head>
<body>
  <h1>AI Platform Services</h1>
  <p>Simple local index for the Docker stack. Opencode Web is preconfigured for Ollama and starts in the mounted home directory so users can browse folders and add projects.</p>
  <div class="links">
        <a href="http://localhost:{opencode_host_port}/" target="_blank" rel="noreferrer">OpenCode Web</a>
        <a href="/health">API health</a>
        <a href="/api/services">Services JSON</a>
  </div>
  <table>
        <thead>
          <tr>
                <th>Category</th>
                <th>Service</th>
                <th>Status</th>
                <th>Reachability</th>
                <th>Link</th>
                <th>Notes</th>
          </tr>
        </thead>
        <tbody>
          {''.join(rows)}
        </tbody>
  </table>
  <p style="margin-top: 12px; color: #666;">Updated {generated_at}</p>
</body>
</html>
        """


@app.get("/", response_class=HTMLResponse)
def root() -> HTMLResponse:
        return HTMLResponse(dashboard_html())


@app.get("/api/overview")
def overview():
        return {
                "service": "api-core",
                "status": "running",
                "environment": os.getenv("APP_ENV", "development"),
        }


@app.get("/api/services")
def services():
        return {
                "generated_at": datetime.now(timezone.utc).isoformat(),
                "services": service_catalog(),
        }


@app.get("/health")
def health():
        return {"status": "ok"}


@app.get("/config")
def config():
        return {
                "database_host": os.getenv("POSTGRES_HOST", "postgres"),
                "database_port": os.getenv("POSTGRES_CONTAINER_PORT", "5432"),
                "database_url_configured": bool(database_url()),
                "qdrant_url": os.getenv("QDRANT_URL", "http://qdrant:6333"),
                "postgres_user": os.getenv("POSTGRES_USER", "aiplatform"),
                "postgres_db": os.getenv("POSTGRES_DB", "aiplatform"),
        }