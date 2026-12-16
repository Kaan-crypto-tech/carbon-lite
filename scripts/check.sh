#!/usr/bin/env bash
# Run the project checks. CI calls the same script, one part per job.
# Usage: scripts/check.sh [backend|mobile|database|image|secrets]...
# Without arguments, runs backend, mobile and secrets.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

check_backend() (
  cd "$repo/backend"
  uv sync --locked
  uv run --locked ruff format --check .
  uv run --locked ruff check .
  uv run --locked python -m app.export_openapi --check
  uv run --locked pytest
)

check_mobile() (
  # The committed client must match backend/openapi.json (needs Java).
  "$repo/scripts/generate_api_client.sh" --check
  cd "$repo/apps/mobile"
  flutter pub get --enforce-lockfile
  dart format --output=none --set-exit-if-changed lib test integration_test
  flutter analyze
  flutter test
)

# Apply every migration to an empty local database, then run all backend tests
# and measure coverage. Deletes local test data.
check_database() (
  trap '"$repo/scripts/local_supabase.sh" stop' EXIT
  # The config reads Google settings from supabase/.env. A fresh clone (and CI)
  # has none, so start from the placeholders; an existing file is never touched.
  [[ -f "$repo/supabase/.env" ]] || cp "$repo/supabase/.env.example" "$repo/supabase/.env"
  "$repo/scripts/local_supabase.sh" start
  "$repo/scripts/local_supabase.sh" reset
  cd "$repo/backend"
  local secret_key publishable_key
  secret_key=$("$repo/scripts/local_supabase.sh" secret-key)
  publishable_key=$("$repo/scripts/local_supabase.sh" publishable-key)
  # Fixed, well-known local addresses. The secret key is read from the stack.
  CARBONLITE_TEST_DATABASE_URL=postgresql://carbonlite_api:carbonlite-local-only@127.0.0.1:54322/postgres \
    CARBONLITE_TEST_ADMIN_DATABASE_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres \
    CARBONLITE_TEST_SUPABASE_URL=http://127.0.0.1:54321 \
    CARBONLITE_TEST_SUPABASE_SECRET_KEY=$secret_key \
    CARBONLITE_TEST_SUPABASE_PUBLISHABLE_KEY=$publishable_key \
    CARBONLITE_TEST_MAILBOX_URL=http://127.0.0.1:54324 \
    uv run --locked pytest -m "database or not database" --cov
)

# Build the backend image and check that it starts without root rights.
check_image() (
  engine=docker
  command -v docker >/dev/null 2>&1 || engine=podman
  image=carbonlite-backend:check
  "$engine" build --tag "$image" "$repo/backend"
  # No ports are published, and the unreachable database is intentional.
  container=$("$engine" run --detach --read-only --cap-drop ALL \
    --env CARBONLITE_ENVIRONMENT=production \
    --env CARBONLITE_DATABASE_URL=postgresql://unused@127.0.0.1:1/none \
    --env CARBONLITE_SUPABASE_URL=https://unused.invalid "$image")
  trap '"$engine" rm --force "$container" >/dev/null' EXIT
  if [[ $("$engine" exec "$container" id -u) == 0 ]]; then
    echo "The container runs as root." >&2
    exit 1
  fi
  for _ in {1..20}; do
    if "$engine" exec "$container" python -c \
      'import urllib.request as r; print(r.urlopen("http://127.0.0.1:8000/health", timeout=2).read().decode())' 2>/dev/null; then
      exit 0
    fi
    sleep 1
  done
  echo "The container did not answer /health." >&2
  "$engine" logs "$container" >&2
  exit 1
)

# Scan the commit history and the files that could be committed next.
check_secrets() (
  cd "$repo"
  gitleaks git --no-banner --redact .
  staging=$(mktemp -d)
  trap 'rm -rf -- "$staging"' EXIT
  git ls-files -z --cached --others --exclude-standard |
    while IFS= read -r -d '' file; do
      if [[ -f $file ]]; then printf '%s\0' "$file"; fi
    done |
    tar --null --files-from=- -cf - | tar -xf - -C "$staging"
  gitleaks dir --no-banner --redact "$staging"
)

if (($# == 0)); then
  set -- backend mobile secrets
fi
for part in "$@"; do
  case $part in
    backend | mobile | database | image | secrets)
      echo "== $part"
      "check_$part"
      ;;
    *)
      echo "Usage: scripts/check.sh [backend|mobile|database|image|secrets]..." >&2
      exit 2
      ;;
  esac
done
echo "Passed: $*"
