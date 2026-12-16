#!/usr/bin/env bash
# Build the debug APK for arm64 phones inside a memory limit, so that a
# runaway Gradle build is stopped instead of other programs.
# Set BUILD_MEMORY_MAX to change the limit (default 2500M).
# With --integration-test first, it runs integration_test/ on the connected
# phone under the same limit. Extra arguments (for example
# --dart-define=NAME=value) go to flutter.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

command=(build apk --debug --target-platform android-arm64)
if [[ ${1:-} == --integration-test ]]; then
  shift
  command=(test integration_test)
fi

# GRADLE_OPTS takes precedence over a larger heap in ~/.gradle/gradle.properties.
# One worker, so that Dart compilation and Android tasks do not overlap.
systemd-run --user --quiet --wait --pipe --collect \
  -p MemoryMax="${BUILD_MEMORY_MAX:-2500M}" -p OOMScoreAdjust=900 \
  -p WorkingDirectory="$repo/apps/mobile" \
  -E PATH="$PATH" \
  -E GRADLE_OPTS='-Dorg.gradle.jvmargs=-Xmx1000m\ -XX:MaxMetaspaceSize=512m -Dorg.gradle.daemon.idletimeout=10000 -Dorg.gradle.workers.max=1' \
  flutter "${command[@]}" "$@"
