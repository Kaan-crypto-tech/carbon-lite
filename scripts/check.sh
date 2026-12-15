#!/usr/bin/env bash
# Run the project checks. CI calls the same script, one part per job.
# Usage: scripts/check.sh [backend|mobile|database|secrets]...
# Without arguments, runs everything except the database check.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

check_backend() (
  cd "$repo/backend"
  uv sync --locked
  uv run --locked ruff format --check .
  uv run --locked ruff check .
  uv run --locked pytest --cov
)

check_mobile() (
  cd "$repo/apps/mobile"
  flutter pub get --enforce-lockfile
  dart format --output=none --set-exit-if-changed lib test
  flutter analyze
  flutter test
)

# Apply every migration to an empty local database. Deletes local test data.
check_database() (
  trap '"$repo/scripts/local_supabase.sh" stop' EXIT
  "$repo/scripts/local_supabase.sh" start
  "$repo/scripts/local_supabase.sh" reset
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
    backend | mobile | database | secrets)
      echo "== $part"
      "check_$part"
      ;;
    *)
      echo "Usage: scripts/check.sh [backend|mobile|database|secrets]..." >&2
      exit 2
      ;;
  esac
done
echo "Passed: $*"
