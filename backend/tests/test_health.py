import os
from uuid import UUID

import pytest
from fastapi import FastAPI
from httpx import ASGITransport, AsyncClient
from pydantic import SecretStr

from app.core.config import Environment, Settings
from app.main import create_app

pytestmark = pytest.mark.anyio


async def test_health_works_without_a_database(client: AsyncClient) -> None:
    response = await client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
    assert UUID(response.headers["X-Request-ID"])


async def test_not_ready_when_the_database_is_unreachable(client: AsyncClient) -> None:
    response = await client.get("/ready")

    assert response.status_code == 503
    assert response.json() == {
        "error": {
            "code": "SERVICE_UNAVAILABLE",
            "message": "The service is temporarily unavailable.",
            "request_id": response.headers["X-Request-ID"],
            "details": None,
        }
    }


@pytest.mark.database
async def test_ready_with_the_local_database() -> None:
    url = SecretStr(os.environ["CARBONLITE_TEST_DATABASE_URL"])
    app: FastAPI = create_app(Settings(environment=Environment.TEST, database_url=url))

    async with (
        app.router.lifespan_context(app),
        AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as client,
    ):
        response = await client.get("/ready")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
