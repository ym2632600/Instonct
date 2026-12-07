#!/usr/bin/env sh
# Deploy Instonct on InstaBox. No sudo and no systemd are required.
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$HERE"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker CLI not found. Enable the InstaBox Docker environment first." >&2
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose plugin is required (docker compose)." >&2
  exit 1
fi

if [ ! -f .env ]; then
  cp .env.example .env
  chmod 600 .env
  echo "Created $HERE/.env. Add TELEGRAM_TOKEN and LLM_API_KEY, then rerun this script."
  exit 2
fi
chmod 600 .env
if ! grep -Eq '^TELEGRAM_TOKEN=.+$' .env || ! grep -Eq '^LLM_API_KEY=.+$' .env; then
  echo "Set TELEGRAM_TOKEN and LLM_API_KEY in deploy/instabox/.env first." >&2
  exit 2
fi

docker compose -f compose.yaml config >/dev/null
docker compose -f compose.yaml up -d --build
echo
echo "Instonct deployed. Logs: docker compose -f $HERE/compose.yaml logs -f agent"
echo "Status: docker compose -f $HERE/compose.yaml ps"
