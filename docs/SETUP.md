# CarbonLite — Development Setup

**Last verified:** 2026-12-15 on Pardus 25 (Debian 13 based), x86_64, 7.3 GB RAM, no swap. Windows setup has not been verified.

This guide covers the development tools, the local services and the project checks. Use synthetic data only.

## 1. Required tools

| Tool | Verified version | Source |
|---|---|---|
| Git | 2.47.3 | System package |
| Python | 3.13.5 | System package |
| Java | 21.0.13 | System package |
| Flutter / Dart | 3.50.3 / 3.14.3 | Flutter stable channel |
| Android SDK | Platforms 36 and 37, build tools 36.0.0, NDK 28.2.13676358 | Android Studio |
| Podman | 5.4.2 | System package |
| uv | 0.13.15 | PyPI |
| Supabase CLI | 3.6.0 | GitHub release |
| gitleaks | 8.30.1 | GitHub release |

### Podman (needs administrator rights)

```bash
sudo apt-get install --no-install-recommends \
  podman aardvark-dns uidmap slirp4netns passt fuse-overlayfs
```

`aardvark-dns` is essential: without it containers cannot find each other by name and Supabase fails with `DbSetupError`.

### uv, Supabase CLI and gitleaks (user folder only)

```bash
mkdir -p ~/.local/bin ~/.local/opt/supabase-3.6.0 ~/.local/opt/gitleaks-8.30.1
python3 -m venv ~/.local/opt/uv-0.13.15
~/.local/opt/uv-0.13.15/bin/pip install uv==0.13.15

cd "$(mktemp -d)"
curl -fsSLO https://github.com/supabase/cli/releases/download/v3.6.0/supabase_3.6.0_linux_amd64.tar.gz
curl -fsSLO https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz
sha256sum -c <<'SUMS' || echo "STOP: checksum mismatch, do not extract"
cbba6a39960ff3b4ca8c8052c0ae41dd150d15f0fa50fe1d86e29e2e96890327  supabase_3.6.0_linux_amd64.tar.gz
551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb  gitleaks_8.30.1_linux_x64.tar.gz
SUMS
```

Continue only if both files report a match:

```bash
tar -xzf supabase_3.6.0_linux_amd64.tar.gz -C ~/.local/opt/supabase-3.6.0
tar -xzf gitleaks_8.30.1_linux_x64.tar.gz -C ~/.local/opt/gitleaks-8.30.1
ln -s ~/.local/opt/uv-0.13.15/bin/uv ~/.local/bin/uv
ln -s ~/.local/opt/supabase-3.6.0/supabase ~/.local/bin/supabase
ln -s ~/.local/opt/gitleaks-8.30.1/gitleaks ~/.local/bin/gitleaks
supabase telemetry disable
```

If `~/.local/bin` did not exist before, log out and back in so that it is added to `PATH`.

## 2. Check the environment

```bash
scripts/check_env.sh
```

The script changes nothing and exits with an error if a required tool is missing.

## 3. Local Supabase

Podman publishes the Supabase ports on every network interface, and the local database uses a well-known password. Load the firewall rule once after each reboot:

```bash
sudo nft -f scripts/local_supabase_firewall.nft
```

Then use:

```bash
scripts/local_supabase.sh start
scripts/local_supabase.sh status
scripts/local_supabase.sh stop
```

`start` refuses to run if the ports would be reachable from the network. Do not call `supabase start` directly, because that skips the check. `scripts/local_supabase.sh reset` deletes local data and applies every migration to an empty database.

Only PostgreSQL, Auth, the API gateway and the test mailbox are started. The images need up to about 1.8 GB of disk space.

## 4. Android phone

1. Enable **Developer options** and **USB debugging** on the phone, connect it by USB and accept the prompt.
2. Run `scripts/check_env.sh`; it should report `1 device`.

`adb` is in `~/Android/Sdk/platform-tools`, which may not be on `PATH`.

## 5. Project checks

From a fresh checkout, after installing the tools above:

```bash
scripts/check.sh             # backend, mobile and secret scan
scripts/check.sh backend     # one part only
scripts/check.sh database    # all backend tests with coverage; needs the firewall rule; deletes local test data
scripts/check.sh image       # builds the backend image and checks that it starts
```

The script installs the locked Python and Flutter packages itself. GitHub Actions runs the same script, one part per job (`.github/workflows/ci.yml`), and also builds the debug APK on pull requests. When a tool version changes, update both this guide and the workflow.

After an intended API change, regenerate the contract in `backend/` with `uv run python -m app.export_openapi`, then the Dart client with `scripts/generate_api_client.sh` (needs Java; it downloads a pinned, checksum-verified generator once) and review both differences. `scripts/check.sh mobile` fails if the committed client is out of date.

### Google sign-in (optional, local)

Create OAuth clients in your own Google Cloud project: a web client and an Android client (package `com.carbonlite.app` and the SHA-1 of your debug keystore). Copy `supabase/.env.example` to `supabase/.env` and set the web client ID and the web client secret there. The file is git-ignored; never commit or share the secret. Without it the local stack still starts and the Google button is hidden unless `GOOGLE_WEB_CLIENT_ID` is set when building. Use a separate test Google account: its address is stored in the local database.

### Running the API

```bash
cp .env.example .env         # first time only; never commit .env
scripts/local_supabase.sh start
cd backend
uv run uvicorn --factory app.main:run_app --no-access-log --no-server-header
```

After pulling a new migration, run `scripts/local_supabase.sh reset`. If the API reports a missing setting at startup, compare `.env` with `.env.example`.

Then open `http://127.0.0.1:8000/health`, `/ready` or `/docs`. `/ready` answers 503 while the database is unreachable. Local sign-up emails appear in the test mailbox at `http://127.0.0.1:54324`. Keep `--no-access-log`: the API writes its own request log without query strings or identifiers.

## 6. Building and running the Android app

The app needs three build settings, passed with `--dart-define` (they are public and are never stored in the repository): `API_BASE_URL`, `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`; `GOOGLE_WEB_CLIENT_ID` is optional and shows the Google button. Release builds refuse a non-HTTPS address.

To run on the phone with the local services:

```bash
scripts/local_supabase.sh start        # needs the firewall rule
scripts/run_backend_dev.sh             # in a second terminal
GOOGLE_WEB_CLIENT_ID=<web client id> scripts/run_mobile_dev.sh   # variable optional
```

`run_mobile_dev.sh` builds the debug app, forwards the API, Supabase and the test mailbox to the phone with `adb reverse`, installs and starts it. With `--test` it runs the account flow in `integration_test/` on the phone with a synthetic account that it deletes at the end. Debug builds allow plain HTTP to `127.0.0.1` only; release builds allow HTTPS only. Sign-up sends a 6-digit code to the test mailbox at `http://127.0.0.1:54324` on the computer. Use synthetic accounts only.

To build without installing:

```bash
scripts/build_android_debug.sh [flutter build arguments]
```

The script builds an arm64 debug APK in a separate service limited to 2.5 GB, because the Dart compiler and Gradle together need more than 2 GB. The first build may download Android SDK parts (platform 35 and CMake) into your SDK folder. An unrestricted Gradle build used up the memory of the verified machine and the system closed VS Code. If a build reaches the limit and stops, run it again: finished steps are reused. On the verified machine a build from a fresh clone stopped once and finished on the second run. Keep the project on disk: on that machine `/tmp` is held in memory and counts against the limit. Stop Supabase and close large browser sessions first, and do not run the emulator at the same time.

Release builds are unsigned until protected release signing is set up.

## 7. Networks that inspect HTTPS

Some networks re-sign HTTPS traffic with their own certificate authority. Tools with a built-in certificate list then report a self-signed certificate. Point the tool at the system trust store. Never disable certificate verification.

Python 3.13 checks certificates more strictly and rejected such a network certificate with `Missing Authority Key Identifier` even with the system trust store. Use another network for Python programs that must reach an affected host.
