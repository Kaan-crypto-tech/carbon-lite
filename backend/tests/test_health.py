from uuid import UUID

import pytest
from httpx import AsyncClient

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
