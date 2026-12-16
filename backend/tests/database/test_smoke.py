"""End-to-end smoke test: the real server process, Auth and the test mailbox.

Unlike the other tests it starts the documented Uvicorn command and signs up
the way the app does, with the publishable key and the emailed code.
"""

import os
import re
import socket
import subprocess
import sys
import time
from collections.abc import Callable, Iterator
from pathlib import Path
from uuid import uuid4

import httpx
import pytest

from tests.database.conftest import PASSWORD
from tests.database.test_profiles import PROFILE

BACKEND = Path(__file__).parents[2]


def wait_for[T](attempt: Callable[[], T | None], what: str) -> T:
    deadline = time.monotonic() + 20
    while time.monotonic() < deadline:
        if (result := attempt()) is not None:
            return result
        time.sleep(0.2)
    pytest.fail(f"Timed out waiting for {what}")


@pytest.fixture
def api() -> Iterator[httpx.Client]:
    with socket.socket() as probe:
        probe.bind(("127.0.0.1", 0))
        port = probe.getsockname()[1]
    environment = {
        "PATH": os.environ["PATH"],
        "CARBONLITE_ENVIRONMENT": "test",
        "CARBONLITE_DATABASE_URL": os.environ["CARBONLITE_TEST_DATABASE_URL"],
        "CARBONLITE_SUPABASE_URL": os.environ["CARBONLITE_TEST_SUPABASE_URL"],
    }
    command = [sys.executable, "-m", "uvicorn", "--factory", "app.main:run_app"]
    command += ["--no-access-log", "--no-server-header", "--port", str(port)]
    server = subprocess.Popen(command, cwd=BACKEND, env=environment)  # noqa: S603 - fixed command
    try:
        with httpx.Client(base_url=f"http://127.0.0.1:{port}", timeout=10) as client:

            def ready() -> bool | None:
                assert server.poll() is None, "The server stopped during startup"
                try:
                    return client.get("/ready").is_success or None
                except httpx.TransportError:
                    return None

            wait_for(ready, "the server")
            yield client
    finally:
        server.terminate()
        server.wait(timeout=15)


def sign_up() -> dict[str, str]:
    """Create an account with the emailed code and return its request headers."""
    email = f"synthetic-{uuid4().hex}@example.com"
    auth = httpx.Client(
        base_url=f"{os.environ['CARBONLITE_TEST_SUPABASE_URL']}/auth/v1",
        headers={"apikey": os.environ["CARBONLITE_TEST_SUPABASE_PUBLISHABLE_KEY"]},
    )
    mailbox = httpx.Client(base_url=f"{os.environ['CARBONLITE_TEST_MAILBOX_URL']}/api/v1")
    with auth, mailbox:
        created = auth.post("/signup", json={"email": email, "password": PASSWORD})
        created.raise_for_status()
        assert "access_token" not in created.json(), "Sign-up must wait for the code"

        def code() -> str | None:
            found = mailbox.get("/search", params={"query": f"to:{email}"}).json()["messages"]
            if not found:
                return None
            html = mailbox.get(f"/message/{found[0]['ID']}").json()["HTML"]
            match = re.search(r"\b\d{6}\b", html)
            assert match, "The email contains no 6-digit code"
            return match.group()

        token = wait_for(code, "the confirmation email")
        session = auth.post("/verify", json={"type": "signup", "email": email, "token": token})
        session.raise_for_status()
        return {"Authorization": f"Bearer {session.json()['access_token']}"}


def test_account_flow_through_the_running_server(api: httpx.Client) -> None:
    assert api.get("/v1/me").status_code == 401
    first, second = sign_up(), sign_up()

    saved = api.patch("/v1/me", headers=first, json={"expected_revision": 0, **PROFILE})
    assert saved.status_code == 200, saved.text
    assert api.get("/v1/me", headers=first).json()["country_code"] == PROFILE["country_code"]

    # The second account sees its own empty profile, never the first one's.
    other = api.get("/v1/me", headers=second).json()
    assert (other["revision"], other["country_code"]) == (0, None)

    deleted = api.post("/v1/deletion-requests", headers=first, json={"kind": "account"})
    assert deleted.is_success, deleted.text
    assert api.get("/v1/me", headers=first).status_code == 401
    assert api.get("/v1/me", headers=second).status_code == 200
