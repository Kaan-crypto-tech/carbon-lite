"""Queries limited by row level security to the user of the transaction."""

from typing import Any
from uuid import UUID

from psycopg.types.json import Jsonb

from app.core.database import Connection

_COLUMNS = (
    "SELECT id, name, category, entry, provenance, weekdays, revision, created_at, updated_at"
    " FROM app.routines"
)


async def all_routines(connection: Connection) -> list[dict[str, Any]]:
    cursor = await connection.execute(f"{_COLUMNS} ORDER BY lower(name), id")
    return await cursor.fetchall()


async def find(connection: Connection, routine_id: UUID) -> dict[str, Any] | None:
    cursor = await connection.execute(f"{_COLUMNS} WHERE id = %s", [routine_id])
    return await cursor.fetchone()


async def lock(connection: Connection, routine_id: UUID) -> dict[str, Any] | None:
    cursor = await connection.execute(f"{_COLUMNS} WHERE id = %s FOR UPDATE", [routine_id])
    return await cursor.fetchone()


async def count_locked(connection: Connection) -> int:
    """Count while no other request of the user can add one."""
    await connection.execute(
        "SELECT pg_advisory_xact_lock(hashtextextended(app.current_user_id()::text"
        " || 'routines', 0))"
    )
    cursor = await connection.execute("SELECT count(*) AS n FROM app.routines")
    row = await cursor.fetchone()
    assert row is not None  # noqa: S101 - count(*) always returns a row
    return int(row["n"])


async def insert(connection: Connection, values: dict[str, Any]) -> bool:
    """False if the ID is already in use."""
    cursor = await connection.execute(
        "INSERT INTO app.routines (id, user_id, name, category, entry, provenance, weekdays)"
        " VALUES (%(id)s, app.current_user_id(), %(name)s, %(category)s, %(entry)s,"
        " %(provenance)s, %(weekdays)s) ON CONFLICT (id) DO NOTHING",
        values | {"entry": Jsonb(values["entry"])},
    )
    return cursor.rowcount == 1


async def replace(connection: Connection, values: dict[str, Any]) -> None:
    await connection.execute(
        "UPDATE app.routines SET name = %(name)s, entry = %(entry)s,"
        " provenance = %(provenance)s, weekdays = %(weekdays)s, revision = revision + 1,"
        " updated_at = now() WHERE id = %(id)s",
        values | {"entry": Jsonb(values["entry"])},
    )


async def delete(connection: Connection, routine_id: UUID) -> None:
    await connection.execute("DELETE FROM app.routines WHERE id = %s", [routine_id])
