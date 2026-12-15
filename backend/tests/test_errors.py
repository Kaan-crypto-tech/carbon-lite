from http import HTTPStatus

import pytest
from fastapi import FastAPI, HTTPException
from fastapi.responses import StreamingResponse
from httpx import AsyncClient
from pydantic import BaseModel, ConfigDict

from app.core.errors import AppError

pytestmark = pytest.mark.anyio

SENSITIVE = "synthetic-sensitive-value"


class Payload(BaseModel):
    model_config = ConfigDict(extra="forbid")

    amount: int


@pytest.fixture(autouse=True)
def failing_routes(app: FastAPI) -> None:
    @app.post("/test/payload")
    async def accept(payload: Payload) -> None: ...

    @app.get("/test/crash/{item}")
    async def crash(item: str) -> None:
        raise RuntimeError(f"failed for {SENSITIVE} {item}")

    @app.get("/test/stream")
    async def stream() -> StreamingResponse:
        async def body() -> object:
            yield b"partial"
            raise RuntimeError(SENSITIVE)

        return StreamingResponse(body())

    @app.get("/test/conflict")
    async def conflict() -> None:
        raise AppError(
            HTTPStatus.CONFLICT,
            "REVISION_CONFLICT",
            "The record has changed.",
            details={"current_revision": 3},
        )

    @app.get("/test/http/{status}")
    async def http_error(status: int) -> None:
        raise HTTPException(status, detail=SENSITIVE, headers={"Retry-After": "5"})


async def test_unknown_path(client: AsyncClient) -> None:
    response = await client.get("/missing")

    assert response.status_code == 404
    error = response.json()["error"]
    assert error["code"] == "NOT_FOUND"
    assert error["request_id"] == response.headers["X-Request-ID"]


async def test_wrong_method_keeps_the_allow_header(client: AsyncClient) -> None:
    response = await client.post("/health")

    assert response.status_code == 405
    assert response.json()["error"]["code"] == "METHOD_NOT_ALLOWED"
    assert response.headers["Allow"] == "GET"


async def test_validation_error_names_fields_but_not_values(client: AsyncClient) -> None:
    response = await client.post("/test/payload", json={"amount": SENSITIVE, "extra": SENSITIVE})

    assert response.status_code == 422
    error = response.json()["error"]
    assert error["code"] == "VALIDATION_ERROR"
    assert error["details"] == {
        "fields": [
            {"path": ["body", "amount"], "code": "int_parsing"},
            {"path": ["body", "extra"], "code": "extra_forbidden"},
        ]
    }
    assert SENSITIVE not in response.text


async def test_malformed_json(client: AsyncClient) -> None:
    response = await client.post(
        "/test/payload", content="{", headers={"Content-Type": "application/json"}
    )

    assert response.status_code == 400
    assert response.json()["error"]["code"] == "INVALID_REQUEST"


async def test_application_error_keeps_its_code_and_details(client: AsyncClient) -> None:
    response = await client.get("/test/conflict")

    assert response.status_code == 409
    error = response.json()["error"]
    assert error["code"] == "REVISION_CONFLICT"
    assert error["details"] == {"current_revision": 3}


@pytest.mark.parametrize(
    ("status", "code"),
    [(401, "AUTH_REQUIRED"), (429, "RATE_LIMITED"), (418, "INVALID_REQUEST")],
)
async def test_framework_error_text_is_replaced(
    client: AsyncClient, status: int, code: str
) -> None:
    response = await client.get(f"/test/http/{status}")

    assert response.status_code == status
    assert response.json()["error"]["code"] == code
    assert response.headers["Retry-After"] == "5"
    assert SENSITIVE not in response.text


async def test_unexpected_error_is_hidden_from_response_and_logs(
    client: AsyncClient, caplog: pytest.LogCaptureFixture
) -> None:
    caplog.set_level("INFO")

    response = await client.get("/test/crash/private-id", params={"token": SENSITIVE})

    assert response.status_code == 500
    assert response.json()["error"]["code"] == "INTERNAL_ERROR"
    assert SENSITIVE not in response.text
    carbonlite = [r for r in caplog.records if r.name.startswith("carbonlite")]
    assert [r.getMessage() for r in carbonlite] == ["unhandled error", "request"]
    logged = " ".join(str(vars(record)) for record in carbonlite)
    assert SENSITIVE not in logged
    assert "private-id" not in logged
    assert "/test/crash/{item}" in logged


async def test_error_after_the_response_started_drops_the_original_text(
    client: AsyncClient,
) -> None:
    with pytest.raises(RuntimeError) as error:
        await client.get("/test/stream")

    assert SENSITIVE not in str(error.value)
    assert error.value.__suppress_context__
