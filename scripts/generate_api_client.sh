#!/usr/bin/env bash
# Generate the typed Dart client in packages/carbonlite_api from the committed
# OpenAPI contract (API-010). Needs Java. Never edit the output by hand.
# Usage: scripts/generate_api_client.sh [--check]
#   --check  fail if the committed client differs from a fresh generation.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
version=7.28.0
sha256=5790e99b92fb0d3c423aebe524222fbb7b835e7088bafcc4f241f93f73845b00
jar_url=https://repo.maven.apache.org/maven2/org/openapitools/openapi-generator-cli/$version/openapi-generator-cli-$version.jar
cache=${XDG_CACHE_HOME:-$HOME/.cache}/carbonlite
jar=$cache/openapi-generator-cli-$version.jar
target=$repo/packages/carbonlite_api

verified() { [[ -f $1 ]] && echo "$sha256  $1" | sha256sum --check --status; }

if ! verified "$jar"; then
  mkdir -p "$cache"
  download=$(mktemp "$cache/download.XXXXXX")
  trap 'rm -f -- "$download"' EXIT
  curl --fail --silent --show-error --location --output "$download" "$jar_url"
  if ! verified "$download"; then
    echo "The downloaded generator does not match the pinned checksum." >&2
    exit 1
  fi
  mv -- "$download" "$jar"
fi

output=$(mktemp -d)
trap 'rm -rf -- "$output"' EXIT
java -Xmx700m -jar "$jar" generate \
  --generator-name dart \
  --input-spec "$repo/backend/openapi.json" \
  --config "$repo/scripts/openapi_generator.json" \
  --output "$output" \
  --global-property apis,models,supportingFiles,modelDocs=false,apiDocs=false,modelTests=false,apiTests=false \
  --skip-validate-spec >/dev/null

# Keep the package itself. Drop publishing helpers and unused generated files.
rm -rf -- "$output/.travis.yml" "$output/git_push.sh" "$output/.gitignore" "$output/doc" "$output/test"

if [[ ${1:-} == --check ]]; then
  if ! diff --recursive --brief --exclude=.dart_tool --exclude=pubspec.lock "$output" "$target" >/dev/null; then
    echo "packages/carbonlite_api is out of date. Run: scripts/generate_api_client.sh" >&2
    diff --recursive --brief --exclude=.dart_tool --exclude=pubspec.lock "$output" "$target" >&2 || true
    exit 1
  fi
  exit 0
fi

rm -rf -- "$target"
mkdir -p "$target"
cp -R "$output"/. "$target"/
