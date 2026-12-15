"""Consent queries. Row level security limits them to the current user."""

from typing import Any
from uuid import UUID

from app.core.database import Connection


async def find_states(connection: Connection) -> dict[str, dict[str, Any]]:
    cursor = await connection.execute(
        "SELECT s.purpose, s.granted, e.occurred_at, d.version"
        " FROM private.consent_states s"
        " JOIN private.consent_events e ON e.id = s.last_event_id"
        " JOIN private.consent_documents d ON d.id = e.document_id"
    )
    return {row["purpose"]: row async for row in cursor}


async def find_current_documents(connection: Connection) -> list[dict[str, Any]]:
    """Every locale of the newest published version for each purpose."""
    cursor = await connection.execute(
        "SELECT id, purpose, version, locale, body FROM ("
        "  SELECT *, max(version) OVER (PARTITION BY purpose) AS newest"
        "  FROM private.consent_documents"
        ") AS documents WHERE version = newest"
    )
    return await cursor.fetchall()


async def lock_state(connection: Connection, purpose: str) -> dict[str, Any]:
    """Create the state row if needed and lock it, so that changes run in turn."""
    await connection.execute(
        "INSERT INTO private.consent_states (user_id, purpose)"
        " VALUES (app.current_user_id(), %s) ON CONFLICT DO NOTHING",
        (purpose,),
    )
    cursor = await connection.execute(
        "SELECT granted, last_event_id FROM private.consent_states"
        " WHERE user_id = app.current_user_id() AND purpose = %s FOR UPDATE",
        (purpose,),
    )
    state = await cursor.fetchone()
    if state is None:
        raise RuntimeError("consent state is missing after insert")
    return state


async def find_event_document(connection: Connection, event_id: UUID) -> dict[str, Any]:
    cursor = await connection.execute(
        "SELECT d.id, d.version FROM private.consent_events e"
        " JOIN private.consent_documents d ON d.id = e.document_id WHERE e.id = %s",
        (event_id,),
    )
    document = await cursor.fetchone()
    if document is None:
        raise RuntimeError("consent event has no document")
    return document


async def record_change(
    connection: Connection, purpose: str, document_id: UUID, *, granted: bool
) -> None:
    cursor = await connection.execute(
        "INSERT INTO private.consent_events (user_id, purpose, document_id, event_type)"
        " VALUES (app.current_user_id(), %s, %s, %s) RETURNING id",
        (purpose, document_id, "grant" if granted else "withdraw"),
    )
    event = await cursor.fetchone()
    if event is None:
        raise RuntimeError("consent event was not stored")
    await connection.execute(
        "UPDATE private.consent_states SET granted = %s, last_event_id = %s"
        " WHERE user_id = app.current_user_id() AND purpose = %s",
        (granted, event["id"], purpose),
    )
