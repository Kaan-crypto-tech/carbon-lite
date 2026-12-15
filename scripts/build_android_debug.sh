#!/usr/bin/env bash
# Build the debug APK for arm64 phones inside a memory limit, so that a
# runaway Gradle build is stopped instead of other programs.
# Set BUILD_MEMORY_MAX to change the limit (default 2G).
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

# GRADLE_OPTS takes precedence over a larger heap in ~/.gradle/gradle.properties.
systemd-run --user --quiet --wait --pipe --collect \
  -p MemoryMax="${BUILD_MEMORY_MAX:-2G}" -p OOMScoreAdjust=900 \
  -p WorkingDirectory="$repo/apps/mobile" \
  -E PATH="$PATH" \
  -E GRADLE_OPTS='-Dorg.gradle.jvmargs=-Xmx1000m\ -XX:MaxMetaspaceSize=512m -Dorg.gradle.daemon.idletimeout=10000' \
  flutter build apk --debug --target-platform android-arm64
