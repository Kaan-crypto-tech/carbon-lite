"""Sign-up, access without a valid session, and account deletion."""

import os
from uuid import uuid4

import httpx
import pytest
from fastapi import FastAPI
from httpx import AsyncClient
from psycopg import AsyncConnection, sql
from psycopg.rows import DictRow

from tests.database.conftest import PASSWORD, CreateAccount
from tests.database.test_consent import grant, publish
from tests.database.test_consumption import correct, log
from tests.database.test_onboarding import UNKNOWN, submit
from tests.database.test_profiles import PROFILE
from tests.database.test_routines import save_routine
from tests.database.test_transport import log_trip

pytestmark = pytest.mark.anyio

ACTIVITY_ID = uuid4()
ENDPOINTS = [
    ("GET", "/v1/me"),
    ("PATCH", "/v1/me"),
    ("GET", "/v1/me/preferences"),
    ("PATCH", "/v1/me/preferences"),
    ("GET", "/v1/consents"),
    ("POST", "/v1/consents/telemetry/grant"),
    ("POST", "/v1/consents/telemetry/withdraw"),
    ("POST", "/v1/deletion-requests"),
    ("GET", "/v1/onboarding/definition"),
    ("POST", "/v1/onboarding/responses"),
    ("GET", "/v1/onboarding/responses/current"),
    ("GET", "/v1/catalogs/food"),
    ("GET", "/v1/catalogs/transport"),
    ("GET", "/v1/catalogs/airports"),
    ("POST", "/v1/consumption"),
    ("GET", "/v1/consumption"),
    ("GET", "/v1/consumption/history"),
    ("GET", "/v1/footprints"),
    ("PATCH", f"/v1/consumption/{ACTIVITY_ID}"),
    ("DELETE", f"/v1/consumption/{ACTIVITY_ID}"),
    ("GET", "/v1/routines"),
    ("POST", "/v1/routines"),
    ("PATCH", f"/v1/routines/{ACTIVITY_ID}"),
    ("DELETE", f"/v1/routines/{ACTIVITY_ID}"),
]


async def places_naming(admin: AsyncConnection[DictRow], *values: str) -> set[str]:
    """Search every table of the relevant schemas for any of the values."""
    cursor = await admin.execute(
        "SELECT schemaname, tablename FROM pg_tables"
        " WHERE schemaname IN ('app', 'private', 'science', 'auth', 'public')"
    )
    found = set()
    for table in await cursor.fetchall():
        name = (table["schemaname"], table["tablename"])
        match = await admin.execute(
            sql.SQL("SELECT 1 FROM {} AS t WHERE t::text LIKE ANY(%s) LIMIT 1").format(
                sql.Identifier(*name)
            ),
            ([f"%{value}%" for value in values],),
        )
        if await match.fetchone():
            found.add(".".join(name))
    return found


async def test_every_endpoint_needs_a_session(client: AsyncClient, app: FastAPI) -> None:
    documented = {
        (
            method.upper(),
            path.format(purpose="telemetry", activity_id=ACTIVITY_ID, routine_id=ACTIVITY_ID),
        )
        for path, methods in app.openapi()["paths"].items()
        for method in methods
        if path.startswith("/v1/")
    }
    assert documented == set(ENDPOINTS)

    for method, path in ENDPOINTS:
        for headers in ({}, {"Authorization": "Bearer invalid"}, {"Authorization": "Basic eDp5"}):
            response = await client.request(method, path, headers=headers, json={})
            assert response.status_code == 401, (method, path)
            assert response.json()["error"]["code"] == "AUTH_REQUIRED"
            assert response.headers["WWW-Authenticate"] == "Bearer"


async def test_sign_up_requires_a_confirmed_email_and_a_longer_password() -> None:
    url = os.environ["CARBONLITE_TEST_SUPABASE_URL"] + "/auth/v1"
    key = {"apikey": os.environ["CARBONLITE_TEST_SUPABASE_SECRET_KEY"]}
    credentials = {"email": f"synthetic-{uuid4().hex}@example.com", "password": PASSWORD}
    async with httpx.AsyncClient(headers=key) as http:
        weak = await http.post(f"{url}/signup", json=credentials | {"password": "short12"})
        assert weak.status_code == 422

        created = await http.post(f"{url}/signup", json=credentials)
        assert created.status_code == 200
        assert "access_token" not in created.json()

        login = await http.post(f"{url}/token?grant_type=password", json=credentials)
        assert login.status_code == 400
        assert login.json()["error_code"] == "email_not_confirmed"


async def test_account_deletion_removes_every_trace(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    alice, bob = await create_account(), await create_account()
    document = (await publish(admin, "telemetry"))["tr"]
    for account in (alice, bob):
        profile = PROFILE | {"expected_revision": 0}
        for response in (
            await client.patch("/v1/me", headers=account.headers, json=profile),
            await client.patch(
                "/v1/me/preferences", headers=account.headers, json={"expected_revision": 0}
            ),
            await grant(client, account, "telemetry", document),
        ):
            assert response.status_code == 200
        await submit(client, account, UNKNOWN)
        entry = await log(client, account)
        await correct(client, account, entry, amount=50)
        await log_trip(client, account, mode="walking", instead_of={"mode": "bus"})
        await save_routine(client, account)
    # A record that Auth itself would not remove together with the user.
    await admin.execute(
        "INSERT INTO auth.audit_log_entries (id, payload, created_at, ip_address)"
        " VALUES (%s, json_build_object('actor_id', %s::text), now(), '')",
        (uuid4(), str(alice.user_id)),
    )
    # Proves that the search finds data before it is used to prove absence.
    before = await places_naming(admin, str(alice.user_id), alice.email)
    assert {
        "app.profiles",
        "app.preferences",
        "private.consent_events",
        "private.consent_states",
        "app.survey_responses",
        "app.survey_answers",
        "app.activities",
        "app.routines",
        "app.food_details",
        "app.transport_details",
        "app.activity_revisions",
        "app.calculation_runs",
        "app.emission_components",
        "app.scenario_estimates",
        "private.operations",
        "auth.users",
        "auth.sessions",
        "auth.audit_log_entries",
    } <= before

    response = await client.post(
        "/v1/deletion-requests", headers=alice.headers, json={"kind": "account"}
    )

    assert response.status_code == 200
    assert response.json()["status"] == "completed"
    assert await places_naming(admin, str(alice.user_id), alice.email) == set()
    assert (await client.get("/v1/me", headers=alice.headers)).status_code == 401
    assert (await client.get("/v1/me", headers=bob.headers)).json()["revision"] == 1


async def test_deletion_needs_an_explicit_kind(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    headers = (await create_account()).headers

    for body in ({}, {"kind": "everything"}, {"kind": "account", "user_id": str(uuid4())}):
        response = await client.post("/v1/deletion-requests", headers=headers, json=body)
        assert response.status_code == 422
    assert (await client.get("/v1/me", headers=headers)).status_code == 200
