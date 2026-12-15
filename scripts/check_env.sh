#!/usr/bin/env bash
# Read-only check of the CarbonLite development environment (P0-02).
# Installs and changes nothing. Exits 1 if a required tool is missing.
set -uo pipefail

missing=0

report() { printf '%-8s %-14s %s\n' "$1" "$2" "$3"; }

# check <required|optional> <name> <command> [args...]
check() {
  local level=$1 name=$2 output
  shift 2
  if ! command -v "$1" >/dev/null 2>&1; then
    if [[ $level == required ]]; then
      missing=$((missing + 1))
      report MISSING "$name" "required"
    else
      report ABSENT "$name" "optional"
    fi
    return
  fi
  if output=$("$@" 2>&1); then
    report OK "$name" "${output%%$'\n'*}"
  else
    missing=$((missing + 1))
    report FAILED "$name" "found, but the version command failed"
  fi
}

sdk=${ANDROID_HOME:-$HOME/Android/Sdk}
# adb is commonly installed with the SDK without being on PATH.
PATH="$PATH:$sdk/platform-tools"

check required git git --version
check required python3 python3 --version
check required uv uv --version
check required flutter flutter --version
check required dart dart --version
check required java java -version
check required adb adb --version
check required supabase supabase --version
check required gitleaks gitleaks version

# Either container engine can run the local Supabase services.
if command -v podman >/dev/null 2>&1; then
  check required podman podman --version
  # Without aardvark-dns, Podman containers cannot resolve each other by name
  # and the local Supabase database setup fails.
  if [[ -x /usr/lib/podman/aardvark-dns || -x /usr/libexec/podman/aardvark-dns ]]; then
    report OK aardvark-dns "container name resolution available"
  else
    missing=$((missing + 1))
    report MISSING aardvark-dns "required by podman"
  fi
else
  check required docker docker --version
fi

# Report device state only: serial numbers must not end up in shared output.
if command -v adb >/dev/null 2>&1; then
  states=$(timeout 20 adb devices 2>/dev/null | awk 'NR > 1 && NF >= 2 { print $2 }' | sort | uniq -c | xargs)
  report INFO "adb devices" "${states:-none}"
fi

if [[ -r /proc/meminfo ]]; then
  report INFO memory "$(awk '/^MemTotal|^MemAvailable|^SwapTotal/ { printf "%s %.1f GiB  ", $1, $2 / 1048576 }' /proc/meminfo)"
fi

if ((missing > 0)); then
  printf '\n%d required check(s) did not pass.\n' "$missing"
  exit 1
fi
printf '\nAll required tools are available.\n'
