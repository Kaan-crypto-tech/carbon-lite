#!/usr/bin/env bash
# Run the backend on this computer for development, reachable on 127.0.0.1:8000.
# Needs the local Supabase stack (scripts/local_supabase.sh start) and a .env
# copied from .env.example. The phone reaches it through "adb reverse".
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
if [[ ! -f "$repo/.env" ]]; then
  echo "Missing .env. Copy .env.example to .env first." >&2
  exit 1
fi
cd "$repo/backend"
# Same flags as docs/SETUP.md: the API writes its own request log.
exec uv run --locked uvicorn --factory app.main:run_app --no-access-log \
  --no-server-header --host 127.0.0.1 --port 8000 "$@"
