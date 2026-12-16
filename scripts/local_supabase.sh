#!/usr/bin/env bash
# Run the trimmed local Supabase stack (PostgreSQL, Auth, gateway, test mail).
# Usage: scripts/local_supabase.sh start|reset|stop|status|secret-key|publishable-key
# reset deletes local data and applies all migrations to an empty database.
# Synthetic data only. Set SUPABASE_WORKDIR to use another project folder.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
workdir=${SUPABASE_WORKDIR:-$repo}
excluded=realtime,storage-api,imgproxy,postgrest,postgres-meta,studio,edge-runtime,logflare,vector,supavisor

# Succeeds only if the Supabase port range is unreachable through this
# machine's network addresses. Uses a short-lived listener, so it runs before
# any database is exposed and needs no root access.
ports_are_private() {
  python3 - <<'PY'
import socket
import subprocess
import sys

addresses = [
    a.split("%")[0]
    for a in subprocess.run(
        ["hostname", "-I"], capture_output=True, text=True, check=True
    ).stdout.split()
]


def bindable_port(family, wildcard):
    for port in range(54320, 54330):
        server = socket.socket(family, socket.SOCK_STREAM)
        server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        if family == socket.AF_INET6:
            server.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_V6ONLY, 1)
        try:
            server.bind((wildcard, port))
            server.listen()
            return server, port
        except OSError:
            server.close()
    sys.exit("No free port in 54320-54329 to run the firewall check.")


for address in addresses:
    v6 = ":" in address
    family = socket.AF_INET6 if v6 else socket.AF_INET
    server, port = bindable_port(family, "::" if v6 else "0.0.0.0")
    with server:
        try:
            socket.create_connection((address, port), timeout=3).close()
        except OSError:
            continue
        sys.exit(1)
PY
}

engine=docker

# Docker is used when installed (as in CI), otherwise rootless Podman.
select_engine() {
  if ! command -v docker >/dev/null 2>&1; then
    engine=podman
    systemctl --user start podman.socket
    DOCKER_HOST="unix://${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/podman/podman.sock"
    export DOCKER_HOST
  fi
}

case "${1:-}" in
  start)
    if ! ports_are_private; then
      echo "Refusing to start: the local Supabase ports would be reachable from the network." >&2
      echo "Load the firewall rule first: sudo nft -f scripts/local_supabase_firewall.nft" >&2
      exit 1
    fi
    select_engine
    # The CLI prints local keys on success; use 'supabase status' to see them.
    supabase start --workdir "$workdir" --exclude "$excluded" >/dev/null
    echo "Local Supabase is running. Stop it with: scripts/local_supabase.sh stop"
    ;;
  reset)
    select_engine
    supabase db reset --workdir "$workdir"
    ;;
  # Prints the local service key for automated tests. It only works locally.
  secret-key)
    select_engine
    supabase status --workdir "$workdir" --output env 2>/dev/null | sed -n 's/^SECRET_KEY="\(.*\)"$/\1/p'
    ;;
  # Prints the local publishable key, which the app needs. It is public by
  # design and only works against this local stack.
  publishable-key)
    select_engine
    supabase status --workdir "$workdir" --output env 2>/dev/null | sed -n 's/^PUBLISHABLE_KEY="\(.*\)"$/\1/p'
    ;;
  stop)
    select_engine
    # Podman sometimes reports an error although the containers do stop.
    # A second call then finishes the cleanup; a real failure still fails.
    supabase stop --workdir "$workdir" || { sleep 3; supabase stop --workdir "$workdir"; }
    ;;
  status)
    select_engine
    "$engine" ps --filter name=supabase_ --format '{{.Names}}  {{.Status}}'
    ;;
  *)
    echo "Usage: scripts/local_supabase.sh start|reset|stop|status|secret-key|publishable-key" >&2
    exit 2
    ;;
esac
