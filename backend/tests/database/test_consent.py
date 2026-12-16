import asyncio
from uuid import UUID, uuid4

import pytest
from httpx import AsyncClient, Response
from psycopg import AsyncConnection
from psycopg.errors import RaiseException
from psycopg.rows import DictRow

from tests.database.conftest import Account, CreateAccount

pytestmark = pytest.mark.anyio


async def publish(admin: AsyncConnection[DictRow], purpose: str) -> dict[str, UUID]:
    """Publish a new synthetic version of a consent text in both languages."""
    cursor = await admin.execute(
        "INSERT INTO private.consent_documents (purpose, version, locale, body)"
        " SELECT %(purpose)s, (SELECT coalesce(max(version), 0) + 1"
        "   FROM private.consent_documents WHERE purpose = %(purpose)s),"
        " locale, 'Synthetic text ' || locale FROM unnest(ARRAY['tr', 'en']) AS locale"
        " RETURNING locale, id",
        {"purpose": purpose},
    )
    return {row["locale"]: row["id"] for row in await cursor.fetchall()}


async def grant(client: AsyncClient, account: Account, purpose: str, document: UUID) -> Response:
    return await client.post(
        f"/v1/consents/{purpose}/grant",
        headers=account.headers,
        json={"document_id": str(document)},
    )


async def granted(client: AsyncClient, account: Account) -> dict[str, bool]:
    response = await client.get("/v1/consents", headers=account.headers)
    assert response.status_code == 200
    return {item["purpose"]: item["granted"] for item in response.json()["items"]}


async def events(admin: AsyncConnection[DictRow], account: Account) -> list[str]:
    cursor = await admin.execute(
        "SELECT event_type FROM private.consent_events WHERE user_id = %s ORDER BY occurred_at",
        (account.user_id,),
    )
    return [row["event_type"] for row in await cursor.fetchall()]


async def test_consents_are_off_by_default_and_independent(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    alice, bob = await create_account(), await create_account()
    off = {"research": False, "shared_training": False, "telemetry": False}
    assert await granted(client, alice) == off
    document = (await publish(admin, "telemetry"))["tr"]

    response = await grant(client, alice, "telemetry", document)

    assert response.status_code == 200
    assert await granted(client, alice) == off | {"telemetry": True}
    assert await granted(client, bob) == off


async def test_grant_and_withdraw_are_recorded_once(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    document = (await publish(admin, "shared_training"))["en"]

    responses = await asyncio.gather(
        *(grant(client, account, "shared_training", document) for _ in range(4))
    )
    assert {response.status_code for response in responses} == {200}
    assert await events(admin, account) == ["grant"]

    for _ in range(2):
        response = await client.post(
            "/v1/consents/shared_training/withdraw", headers=account.headers
        )
        assert response.status_code == 200
        assert response.json()["granted"] is False
        assert response.json()["granted_version"] is None
    assert await events(admin, account) == ["grant", "withdraw"]


async def test_new_document_version_needs_a_new_grant(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    old = (await publish(admin, "telemetry"))["tr"]
    first = (await grant(client, account, "telemetry", old)).json()
    new = (await publish(admin, "telemetry"))["tr"]

    outdated = await grant(client, account, "telemetry", old)
    assert outdated.status_code == 409
    assert outdated.json()["error"]["code"] == "CONSENT_DOCUMENT_OUTDATED"

    listed = await client.get("/v1/consents", headers=account.headers, params={"locale": "tr"})
    telemetry = next(item for item in listed.json()["items"] if item["purpose"] == "telemetry")
    assert telemetry["granted_version"] == first["granted_version"]
    assert telemetry["available_document"]["version"] == first["granted_version"] + 1

    accepted = (await grant(client, account, "telemetry", new)).json()
    assert accepted["granted_version"] == first["granted_version"] + 1
    assert await events(admin, account) == ["grant", "grant"]


async def test_research_consent_is_locked(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    document = (await publish(admin, "research"))["tr"]

    response = await grant(client, account, "research", document)

    assert response.status_code == 409
    assert response.json()["error"]["code"] == "CONSENT_NOT_AVAILABLE"
    assert (await granted(client, account))["research"] is False
    listed = (await client.get("/v1/consents", headers=account.headers)).json()["items"]
    assert next(i for i in listed if i["purpose"] == "research")["available_document"] is None
    withdrawal = await client.post("/v1/consents/research/withdraw", headers=account.headers)
    assert withdrawal.status_code == 200


async def test_document_of_another_purpose_is_rejected(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    await publish(admin, "telemetry")
    training = (await publish(admin, "shared_training"))["tr"]

    for document in (training, uuid4()):
        response = await grant(client, account, "telemetry", document)
        assert response.status_code == 409
    unknown = await client.post("/v1/consents/marketing/withdraw", headers=account.headers)
    assert unknown.status_code == 422


async def test_published_documents_cannot_change(admin: AsyncConnection[DictRow]) -> None:
    document = (await publish(admin, "telemetry"))["tr"]

    for statement in (
        "UPDATE private.consent_documents SET body = 'changed' WHERE id = %s",
        "DELETE FROM private.consent_documents WHERE id = %s",
    ):
        with pytest.raises(RaiseException, match="cannot be changed"):
            await admin.execute(statement, (document,))
