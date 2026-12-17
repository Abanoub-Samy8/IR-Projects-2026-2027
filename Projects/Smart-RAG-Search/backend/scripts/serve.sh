#!/usr/bin/env bash
# Start the Smart RAG Search backend on the LAN. Idempotent: does nothing if already up.
set -euo pipefail
cd "$(dirname "$0")/.."
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8000}"
mkdir -p data/logs
if ss -ltn 2>/dev/null | grep -q ":${PORT} "; then
  echo "Smart RAG Search backend already listening on :${PORT}"
  exit 0
fi
exec ./.venv/bin/python app.py serve --host "$HOST" --port "$PORT"
