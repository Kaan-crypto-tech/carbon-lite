"""Queries limited by row level security to the user of the transaction."""

from typing import Any
from uuid import UUID

from psycopg.types.json import Jsonb

from app.core.database import Connection

_DEFINITION = "SELECT id, definition, published_at FROM app.survey_definitions"


async def latest_definition(connection: Connection, survey_key: str) -> dict[str, Any] | None:
    cursor = await connection.execute(
        f"{_DEFINITION} WHERE survey_key = %s ORDER BY version DESC LIMIT 1", [survey_key]
    )
    return await cursor.fetchone()


async def definition(connection: Connection, definition_id: UUID) -> dict[str, Any] | None:
    cursor = await connection.execute(f"{_DEFINITION} WHERE id = %s", [definition_id])
    return await cursor.fetchone()


async def insert_response(
    connection: Connection, definition_id: UUID, answers: list[dict[str, Any]]
) -> dict[str, Any]:
    cursor = await connection.execute(
        "INSERT INTO app.survey_responses (user_id, definition_id)"
        " VALUES (app.current_user_id(), %s) RETURNING id, definition_id, submitted_at",
        [definition_id],
    )
    response = await cursor.fetchone()
    assert response is not None  # noqa: S101 - an INSERT ... RETURNING returns a row
    async with connection.cursor() as batch:
        await batch.executemany(
            "INSERT INTO app.survey_answers"
            " (response_id, user_id, question_key, item, answer, provenance)"
            " VALUES (%s, app.current_user_id(), %s, %s, %s, 'approximate')",
            [(response["id"], a["question_key"], a["item"], Jsonb(a["answer"])) for a in answers],
        )
    return response


async def latest_response(connection: Connection, survey_key: str) -> dict[str, Any] | None:
    cursor = await connection.execute(
        "SELECT r.id, r.definition_id, r.submitted_at, d.version"
        " FROM app.survey_responses r JOIN app.survey_definitions d ON d.id = r.definition_id"
        " WHERE d.survey_key = %s ORDER BY r.submitted_at DESC, r.id LIMIT 1",
        [survey_key],
    )
    return await cursor.fetchone()


async def answers(connection: Connection, response_id: UUID) -> list[dict[str, Any]]:
    cursor = await connection.execute(
        "SELECT question_key, item, answer FROM app.survey_answers WHERE response_id = %s",
        [response_id],
    )
    return await cursor.fetchall()
