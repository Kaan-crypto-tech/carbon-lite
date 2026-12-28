"""Fixtures for tests against the local Supabase database and Auth service.

Every account is synthetic and created for one test.
"""

import os
from collections.abc import AsyncIterator, Awaitable, Callable
from dataclasses import dataclass
from functools import partial
from uuid import UUID, uuid4

import httpx
import pytest
from fastapi import FastAPI
from httpx import ASGITransport, AsyncClient
from psycopg import AsyncConnection
from psycopg.rows import DictRow, dict_row
from pydantic import HttpUrl, SecretStr

from app.core.config import Environment, Settings
from app.main import create_app
from app.modules.carbon.factors import FactorSet
from app.modules.science import service as science

PASSWORD = "synthetic-password"  # noqa: S105 - test value


@dataclass(frozen=True)
class Account:
    user_id: UUID
    email: str
    token: str

    @property
    def headers(self) -> dict[str, str]:
        return {"Authorization": f"Bearer {self.token}"}


type CreateAccount = Callable[[], Awaitable[Account]]
# Food factors are (value, basis). Others are (value, activity, unit).
type Activate = Callable[[dict[str, tuple[str, ...]]], Awaitable[None]]


def pytest_collection_modifyitems(items: list[pytest.Item]) -> None:
    for item in items:
        if "database" in item.path.parts:
            item.add_marker(pytest.mark.database)


@pytest.fixture
def settings() -> Settings:
    return Settings(
        environment=Environment.TEST,
        database_url=SecretStr(os.environ["CARBONLITE_TEST_DATABASE_URL"]),
        supabase_url=HttpUrl(os.environ["CARBONLITE_TEST_SUPABASE_URL"]),
    )


@pytest.fixture
def app(settings: Settings) -> FastAPI:
    return create_app(settings)


@pytest.fixture
async def client(app: FastAPI) -> AsyncIterator[AsyncClient]:
    async with (
        app.router.lifespan_context(app),
        AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as http,
    ):
        yield http


@pytest.fixture
async def admin() -> AsyncIterator[AsyncConnection[DictRow]]:
    """The database owner, for preparing and inspecting test data."""
    connection = await AsyncConnection.connect(
        os.environ["CARBONLITE_TEST_ADMIN_DATABASE_URL"], autocommit=True, row_factory=dict_row
    )
    async with connection:
        yield connection


@pytest.fixture
async def auth_service(settings: Settings) -> AsyncIterator[AsyncClient]:
    key = os.environ["CARBONLITE_TEST_SUPABASE_SECRET_KEY"]
    async with httpx.AsyncClient(base_url=settings.auth_issuer, headers={"apikey": key}) as http:
        yield http


@pytest.fixture
def create_account(auth_service: AsyncClient) -> CreateAccount:
    async def create() -> Account:
        email = f"synthetic-{uuid4().hex}@example.com"
        user = await auth_service.post(
            "/admin/users",
            json={"email": email, "password": PASSWORD, "email_confirm": True},
            headers={"Authorization": f"Bearer {auth_service.headers['apikey']}"},
        )
        user.raise_for_status()
        session = await auth_service.post(
            "/token",
            params={"grant_type": "password"},
            json={"email": email, "password": PASSWORD},
        )
        session.raise_for_status()
        return Account(UUID(user.json()["id"]), email, session.json()["access_token"])

    return create


@pytest.fixture
async def activate(admin: AsyncConnection[DictRow]) -> AsyncIterator[Activate]:
    """Put a set of invented factors in use, and none when the test ends."""

    async def use(values: dict[str, tuple[str, ...]]) -> None:
        cursor = await admin.execute("SELECT id FROM science.sources LIMIT 1")
        source = await cursor.fetchone()
        assert source is not None
        cursor = await admin.execute(
            "INSERT INTO science.factor_sets (key, approved_by, approved_on)"
            " VALUES (%s, 'synthetic', '2000-01-01') RETURNING id",
            (f"synthetic-{uuid4().hex}",),
        )
        factor_set = await cursor.fetchone()
        assert factor_set is not None
        for key, spec in values.items():
            value, activity, unit = (
                spec if len(spec) == 3 else (spec[0], f"food_mass_{spec[1]}", "kg")
            )
            cursor = await admin.execute(
                "INSERT INTO science.factor_versions (factor_key, version, value, unit, activity,"
                " status, geography, reference_year, source_id, source_locator, boundary,"
                " gwp_basis, methodology, limitations, approved_by, approved_on)"
                " SELECT %(key)s::text, coalesce(max(version), 0) + 1, %(value)s, %(unit)s,"
                " %(activity)s, 'synthetic', 'nowhere', 2000, %(source)s, 'none', 'none',"
                " 'AR6 GWP100', 'none', 'Invented for tests', 'synthetic', '2000-01-01'"
                " FROM science.factor_versions WHERE factor_key = %(key)s RETURNING id",
                {
                    "key": key,
                    "value": value,
                    "activity": activity,
                    "unit": unit,
                    "source": source["id"],
                },
            )
            version = await cursor.fetchone()
            assert version is not None
            await admin.execute(
                "INSERT INTO science.factor_set_members VALUES (%s, %s, %s)",
                (factor_set["id"], key, version["id"]),
            )
        await admin.execute(
            "INSERT INTO science.factor_set_activations (factor_set_id) VALUES (%s)",
            (factor_set["id"],),
        )

    yield use
    await admin.execute("INSERT INTO science.factor_set_activations (factor_set_id) VALUES (NULL)")


@pytest.fixture
def synthetic_factors(monkeypatch: pytest.MonkeyPatch, activate: Activate) -> Activate:
    monkeypatch.setattr(science, "FactorSet", partial(FactorSet, allow_synthetic=True))
    return activate
