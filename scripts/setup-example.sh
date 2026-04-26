#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "Setting up multi-agent Codex isolation example..."

mkdir -p example/openclaw-workspace
mkdir -p example/hermes-workspace
mkdir -p example/codex-openclaw
mkdir -p example/codex-hermes

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is not installed. Install Docker Desktop first:"
  echo "https://www.docker.com/products/docker-desktop/"
  exit 1
fi

docker compose -f example/docker-compose.yml up -d

echo ""
echo "Setup complete."
echo ""
echo "Running containers:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"
echo ""
echo "Try:"
echo "  docker exec -it multi-agent-codex-isolation-hermes-agent-1 bash"
echo "  ls /"
echo ""
echo "If the container name differs, run: docker ps"
