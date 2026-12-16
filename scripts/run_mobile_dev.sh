#!/usr/bin/env bash
# Build the debug app, install it on the connected Android phone and start it.
# The phone talks to the services on this computer through "adb reverse", so no
# network address leaves the USB cable. Needs: the local Supabase stack, the
# backend (scripts/run_backend_dev.sh) and a phone with USB debugging allowed.
#
# With --test it runs integration_test/ on the phone instead.
#
# Optional: GOOGLE_WEB_CLIENT_ID enables the Google button. It is a public ID.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
adb=${ADB:-$(command -v adb || echo "$HOME/Android/Sdk/platform-tools/adb")}

# A USB connection can drop for a moment, so give the phone time to return.
timeout 30 "$adb" wait-for-device || true
if [[ $("$adb" devices | awk 'NR > 1 && $2 == "device"' | wc -l) -ne 1 ]]; then
  echo "Connect exactly one authorized Android phone (adb devices)." >&2
  exit 1
fi

publishable_key=$("$repo/scripts/local_supabase.sh" publishable-key)
if [[ -z $publishable_key ]]; then
  echo "The local Supabase stack is not running (scripts/local_supabase.sh start)." >&2
  exit 1
fi

defines=(
  --dart-define=API_BASE_URL=http://127.0.0.1:8000
  --dart-define=SUPABASE_URL=http://127.0.0.1:54321
  --dart-define="SUPABASE_PUBLISHABLE_KEY=$publishable_key"
)
if [[ -n ${GOOGLE_WEB_CLIENT_ID:-} ]]; then
  defines+=("--dart-define=GOOGLE_WEB_CLIENT_ID=$GOOGLE_WEB_CLIENT_ID")
fi

# API, Supabase Auth and Mailpit (the local inbox for the confirmation code).
for port in 8000 54321 54324; do
  "$adb" reverse "tcp:$port" "tcp:$port" >/dev/null
done

if [[ ${1:-} == --test ]]; then
  exec "$repo/scripts/build_android_debug.sh" --integration-test "${defines[@]}"
fi

"$repo/scripts/build_android_debug.sh" "${defines[@]}"
"$adb" install -r "$repo/apps/mobile/build/app/outputs/flutter-apk/app-debug.apk"
"$adb" shell monkey -p com.carbonlite.app -c android.intent.category.LAUNCHER 1 >/dev/null
echo "CarbonLite started on the phone."
