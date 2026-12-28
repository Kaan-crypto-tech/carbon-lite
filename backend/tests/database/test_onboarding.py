"""The onboarding survey against the real database (REQ-CORE-001, DB-005)."""

import json
import re
from pathlib import Path
from typing import Any
from uuid import uuid4

import pytest
from httpx import AsyncClient
from psycopg import AsyncConnection
from psycopg.errors import RaiseException
from psycopg.rows import DictRow

from app.modules.onboarding.schemas import SurveyContent
from tests.database.conftest import Account, CreateAccount

pytestmark = pytest.mark.anyio

REPOSITORY = Path(__file__).parents[3]
CONTENT = json.loads(
    (REPOSITORY / "backend/app/modules/onboarding/definitions/onboarding_v1.json").read_text()
)
# The shortest complete submission: "I don't know" to every unconditional question.
UNKNOWN = [
    {"question_key": key, "unknown": True}
    for key in ("food.groups", "transport.modes", "flights.short", "flights.long")
]
ANSWERS = [
    {"question_key": "food.groups", "choices": ["eggs"]},
    {"question_key": "food.frequency", "item": "eggs", "number": 3},
    {"question_key": "food.portion", "item": "eggs", "unknown": True},
    {"question_key": "transport.modes", "choices": []},
    {"question_key": "flights.short", "number": 0},
    {"question_key": "flights.long", "unknown": True},
]


async def definition_id(client: AsyncClient, account: Account) -> str:
    response = await client.get("/v1/onboarding/definition", headers=account.headers)
    assert response.status_code == 200
    return response.json()["id"]


async def submit(
    client: AsyncClient, account: Account, answers: list[dict[str, Any]]
) -> dict[str, Any]:
    body = {"definition_id": await definition_id(client, account), "answers": answers}
    response = await client.post("/v1/onboarding/responses", headers=account.headers, json=body)
    assert response.status_code == 201, response.text
    return response.json()


def test_the_migration_publishes_the_definition_file() -> None:
    migration = (
        REPOSITORY / "supabase/migrations/20261217100000_onboarding_survey.sql"
    ).read_text()
    embedded = re.search(r"\$survey\$(.*)\$survey\$", migration, re.DOTALL)
    assert embedded is not None
    assert json.loads(embedded.group(1)) == CONTENT


async def test_serves_the_published_definition(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    response = await client.get(
        "/v1/onboarding/definition", headers=(await create_account()).headers
    )
    served = response.json()
    # The server adds empty optional fields (null); the content is the same.
    content = {key: served[key] for key in CONTENT}
    assert SurveyContent.model_validate(content) == SurveyContent.model_validate(CONTENT)


async def test_submits_and_reads_back_answers(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    current = await client.get("/v1/onboarding/responses/current", headers=account.headers)
    assert current.status_code == 404

    submitted = await submit(client, account, ANSWERS)
    current = await client.get("/v1/onboarding/responses/current", headers=account.headers)

    assert current.status_code == 200
    assert current.json()["id"] == submitted["id"]
    assert current.json()["version"] == 1
    read = {(a["question_key"], a["item"]): a for a in current.json()["answers"]}
    assert read[("flights.short", None)]["number"] == 0
    assert read[("flights.long", None)]["unknown"] is True
    assert read[("transport.modes", None)]["choices"] == []

    # Stored as given: zero, "none of these" and "unknown" stay distinct.
    cursor = await admin.execute(
        "SELECT question_key, item, answer, provenance FROM app.survey_answers"
        " WHERE response_id = %s",
        (submitted["id"],),
    )
    stored = {(row["question_key"], row["item"]): row for row in await cursor.fetchall()}
    assert stored[("flights.short", "")]["answer"] == {"number": 0}
    assert stored[("flights.long", "")]["answer"] == {"unknown": True}
    assert stored[("transport.modes", "")]["answer"] == {"choices": []}
    assert stored[("food.frequency", "eggs")]["answer"] == {"number": 3}
    assert {row["provenance"] for row in stored.values()} == {"approximate"}


async def test_a_new_submission_replaces_but_keeps_the_old_one(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    first = await submit(client, account, ANSWERS)
    second = await submit(client, account, UNKNOWN)

    current = await client.get("/v1/onboarding/responses/current", headers=account.headers)
    assert current.json()["id"] == second["id"]
    cursor = await admin.execute(
        "SELECT id FROM app.survey_responses WHERE user_id = %s ORDER BY submitted_at",
        (account.user_id,),
    )
    assert [str(row["id"]) for row in await cursor.fetchall()] == [first["id"], second["id"]]


async def test_refuses_incomplete_or_invalid_answers_and_stores_nothing(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    body = {"definition_id": await definition_id(client, account)}
    for answers, code in [
        (UNKNOWN[:-1], "missing"),
        ([*UNKNOWN, {"question_key": "car.fuel", "choice": "diesel"}], "not_asked"),
        ([*UNKNOWN[:-1], {"question_key": "flights.long", "number": 101}], "out_of_range"),
    ]:
        response = await client.post(
            "/v1/onboarding/responses", headers=account.headers, json=body | {"answers": answers}
        )
        assert response.status_code == 422
        assert [field["code"] for field in response.json()["error"]["details"]["fields"]] == [code]

    malformed = [{"question_key": "flights.long", "number": 1, "unknown": True}]
    response = await client.post(
        "/v1/onboarding/responses", headers=account.headers, json=body | {"answers": malformed}
    )
    assert response.status_code == 422

    cursor = await admin.execute(
        "SELECT count(*) AS n FROM app.survey_responses WHERE user_id = %s", (account.user_id,)
    )
    assert await cursor.fetchone() == {"n": 0}


async def test_refuses_answers_to_another_version(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    response = await client.post(
        "/v1/onboarding/responses",
        headers=account.headers,
        json={"definition_id": str(uuid4()), "answers": UNKNOWN},
    )
    assert response.status_code == 409
    error = response.json()["error"]
    assert error["code"] == "SURVEY_DEFINITION_OUTDATED"
    assert error["details"]["current_definition_id"] == await definition_id(client, account)


async def test_users_only_see_their_own_answers(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    alice, bob = await create_account(), await create_account()
    await submit(client, alice, ANSWERS)

    response = await client.get("/v1/onboarding/responses/current", headers=bob.headers)
    assert response.status_code == 404


async def test_published_definitions_cannot_change(admin: AsyncConnection[DictRow]) -> None:
    for statement in (
        "UPDATE app.survey_definitions SET status = 'published'",
        "DELETE FROM app.survey_definitions",
    ):
        with pytest.raises(RaiseException, match="cannot be changed"):
            await admin.execute(statement)


async def test_the_database_refuses_ambiguous_answers(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    response_id = (await submit(client, account, UNKNOWN))["id"]
    for answer in ('{"number": 1, "unknown": true}', '{"unknown": false}', "{}", '{"other": 1}'):
        with pytest.raises(Exception, match="survey_answers_answer_check"):
            await admin.execute(
                "INSERT INTO app.survey_answers"
                " (response_id, user_id, question_key, answer, provenance)"
                " VALUES (%s, %s, 'x', %s, 'approximate')",
                (response_id, account.user_id, answer),
            )
