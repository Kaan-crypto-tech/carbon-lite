"""Row level security, privileges and sessions, checked below the HTTP layer."""

from collections.abc import AsyncIterator
from uuid import uuid4

import psycopg
import pytest
from fastapi import FastAPI
from httpx import AsyncClient
from psycopg import AsyncConnection
from psycopg.errors import InsufficientPrivilege, RaiseException
from psycopg.rows import DictRow

from app.core.auth import Principal, TokenVerifier
from app.core.config import Settings
from app.core.database import Connection, Database
from app.core.errors import AppError
from tests.database.conftest import Account, CreateAccount

pytestmark = pytest.mark.anyio

OWNED_TABLES = [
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
]


@pytest.fixture
async def database(settings: Settings) -> AsyncIterator[Database]:
    # One connection, so that consecutive users are certain to share it.
    database = Database(settings.database_url.get_secret_value(), max_connections=1)
    await database.open()
    yield database
    await database.close()


@pytest.fixture
async def principal_of(settings: Settings) -> AsyncIterator[TokenVerifier]:
    verifier = TokenVerifier(settings.auth_issuer)
    yield verifier
    await verifier.close()


async def insert_profile(connection: Connection, account: Account) -> None:
    await connection.execute(
        "INSERT INTO app.profiles (user_id, language, country_code, timezone, age_band)"
        " VALUES (%s, 'tr', 'TR', 'Europe/Istanbul', '18_plus')",
        (account.user_id,),
    )


async def count(connection: AsyncConnection[DictRow], table: str) -> int:
    cursor = await connection.execute(f"SELECT count(*) AS n FROM {table}")  # type: ignore[arg-type]  # noqa: S608
    row = await cursor.fetchone()
    assert row is not None
    return int(row["n"])


async def test_api_role_is_restricted(admin: AsyncConnection[DictRow]) -> None:
    cursor = await admin.execute(
        "SELECT rolsuper, rolbypassrls, rolcreaterole, rolcreatedb, rolinherit"
        " FROM pg_roles WHERE rolname = 'carbonlite_api'"
    )
    role = await cursor.fetchone()
    assert role is not None
    assert not any(role.values())


async def test_every_table_has_row_level_security(admin: AsyncConnection[DictRow]) -> None:
    cursor = await admin.execute(
        "SELECT c.oid::regclass::text AS name FROM pg_class c"
        " JOIN pg_namespace n ON n.oid = c.relnamespace"
        " WHERE n.nspname IN ('app', 'private', 'science') AND c.relkind IN ('r', 'p')"
        " AND NOT c.relrowsecurity"
    )
    assert await cursor.fetchall() == []


async def test_public_supabase_roles_have_no_access(admin: AsyncConnection[DictRow]) -> None:
    cursor = await admin.execute(
        "SELECT r.name, n.nspname FROM unnest(ARRAY['anon', 'authenticated']) AS r(name)"
        " CROSS JOIN pg_namespace n WHERE n.nspname IN ('app', 'private', 'science')"
        " AND has_schema_privilege(r.name, n.oid, 'USAGE')"
    )
    assert await cursor.fetchall() == []


async def test_users_cannot_reach_each_others_rows(
    database: Database, principal_of: TokenVerifier, create_account: CreateAccount
) -> None:
    alice, bob = await create_account(), await create_account()
    alice_principal = await principal_of.verify(alice.token)
    bob_principal = await principal_of.verify(bob.token)
    async with database.user_transaction(alice_principal) as connection:
        await insert_profile(connection, alice)
        assert await count(connection, "app.profiles") == 1

    async with database.user_transaction(bob_principal) as connection:
        assert await count(connection, "app.profiles") == 0
        cursor = await connection.execute(
            "UPDATE app.profiles SET city = 'changed' WHERE user_id = %s", (alice.user_id,)
        )
        assert cursor.rowcount == 0

    with pytest.raises(InsufficientPrivilege, match="row-level security"):
        async with database.user_transaction(bob_principal) as connection:
            await insert_profile(connection, alice)

    with pytest.raises(InsufficientPrivilege):
        async with database.user_transaction(bob_principal) as connection:
            await connection.execute("DELETE FROM app.profiles")

    with pytest.raises(InsufficientPrivilege):
        async with database.user_transaction(alice_principal) as connection:
            await connection.execute("UPDATE app.profiles SET user_id = %s", (bob.user_id,))


async def test_identity_does_not_stay_on_a_pooled_connection(
    database: Database, principal_of: TokenVerifier, create_account: CreateAccount
) -> None:
    alice = await create_account()
    principal = await principal_of.verify(alice.token)
    async with database.user_transaction(principal) as connection:
        await insert_profile(connection, alice)
        process = connection.info.backend_pid

    # A failed transaction must not leave the identity behind either.
    with pytest.raises(psycopg.errors.DivisionByZero):
        async with database.user_transaction(principal) as connection:
            await connection.execute("SELECT 1 / 0")

    async with database._pool.connection() as connection:
        assert connection.info.backend_pid == process
        cursor = await connection.execute("SELECT app.current_user_id() AS id")
        assert await cursor.fetchone() == {"id": None}
        for table in OWNED_TABLES:
            assert await count(connection, table) == 0


async def test_api_role_cannot_read_auth_or_deletion_records(
    database: Database, principal_of: TokenVerifier, create_account: CreateAccount
) -> None:
    principal = await principal_of.verify((await create_account()).token)

    for table in ("auth.users", "auth.sessions", "private.deletion_requests"):
        with pytest.raises(InsufficientPrivilege):
            async with database.user_transaction(principal) as connection:
                await count(connection, table)


async def test_deletion_needs_a_signed_in_user(database: Database) -> None:
    with pytest.raises(RaiseException, match="no signed-in user"):
        async with database._pool.connection() as connection:
            await connection.execute("SELECT private.delete_current_account()")


async def test_session_must_belong_to_the_user(
    database: Database, principal_of: TokenVerifier, create_account: CreateAccount
) -> None:
    alice = await principal_of.verify((await create_account()).token)
    bob = await principal_of.verify((await create_account()).token)

    for mixed in (Principal(alice.user_id, bob.session_id), Principal(alice.user_id, uuid4())):
        with pytest.raises(AppError) as error:
            async with database.user_transaction(mixed):
                pytest.fail("the transaction must not open")
        assert error.value.status == 401


async def test_signed_out_and_banned_users_lose_access(
    database: Database,
    principal_of: TokenVerifier,
    create_account: CreateAccount,
    auth_service: AsyncClient,
    admin: AsyncConnection[DictRow],
) -> None:
    signed_out, banned = await create_account(), await create_account()
    principals = [await principal_of.verify(account.token) for account in (signed_out, banned)]
    for principal in principals:
        async with database.user_transaction(principal):
            pass

    (await auth_service.post("/logout", headers=signed_out.headers)).raise_for_status()
    await admin.execute(
        "UPDATE auth.users SET banned_until = now() + interval '1 hour' WHERE id = %s",
        (banned.user_id,),
    )

    for principal in principals:
        with pytest.raises(AppError) as error:
            async with database.user_transaction(principal):
                pytest.fail("the transaction must not open")
        assert error.value.status == 401


async def test_api_is_ready(app: FastAPI, client: AsyncClient) -> None:
    response = await client.get("/ready")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
