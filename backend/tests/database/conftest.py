"""Fixtures for tests against the local Supabase database and Auth service.

Every account is synthetic and created for one test.
"""

import os
from collections.abc import AsyncIterator, Awaitable, Callable
from dataclasses import dataclass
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
