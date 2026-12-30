"""Queries limited by row level security to the user of the transaction."""

from datetime import date, datetime
from typing import Any
from uuid import UUID

from psycopg.types.json import Jsonb

from app.core.database import Connection

# Where a page of the history ended: day, creation time and ID of its last entry.
type Position = tuple[date, datetime, UUID]

_ACTIVITY = """
SELECT a.id, a.category, a.local_date, a.timezone, a.quantity, a.unit_code, a.provenance,
       a.revision, a.created_at, a.updated_at,
       d.food_key, d.meal, d.mass_g, d.portion_version_id,
       t.mode, t.distance_km, t.fuel, t.consumption, t.occupants,
       r.id AS run_id, r.factor_set_id, r.method_version, r.calculated_at,
       c.kg_co2e, c.uncomputable, c.method,
       f.factor_key, f.version AS factor_version, f.geography, f.reference_year, f.limitations,
       s.title AS source
FROM app.activities a
LEFT JOIN app.food_details d ON d.activity_id = a.id
LEFT JOIN app.transport_details t ON t.activity_id = a.id
JOIN app.calculation_runs r ON r.activity_id = a.id AND r.is_current
JOIN app.emission_components c ON c.run_id = r.id
LEFT JOIN science.factor_versions f ON f.id = c.factor_version_id
LEFT JOIN science.sources s ON s.id = f.source_id
"""

# One detail table per category (DB-001). Parent and details change together.
_INSERT_DETAILS = {
    "food": "INSERT INTO app.food_details"
    " (activity_id, user_id, food_key, meal, portion_version_id, mass_g)"
    " VALUES (%(id)s, app.current_user_id(), %(food_key)s, %(meal)s,"
    " %(portion_version_id)s, %(mass_g)s)",
    "transport": "INSERT INTO app.transport_details"
    " (activity_id, user_id, mode, distance_km, fuel, consumption, occupants)"
    " VALUES (%(id)s, app.current_user_id(), %(mode)s, %(distance_km)s, %(fuel)s,"
    " %(consumption)s, %(occupants)s)",
}
_UPDATE_DETAILS = {
    "food": "UPDATE app.food_details SET food_key = %(food_key)s, meal = %(meal)s,"
    " portion_version_id = %(portion_version_id)s, mass_g = %(mass_g)s"
    " WHERE activity_id = %(id)s",
    "transport": "UPDATE app.transport_details SET mode = %(mode)s,"
    " distance_km = %(distance_km)s, fuel = %(fuel)s, consumption = %(consumption)s,"
    " occupants = %(occupants)s WHERE activity_id = %(id)s",
}


async def start_operation(connection: Connection, operation_id: UUID, request_hash: str) -> bool:
    """Record the operation. False if it was recorded before."""
    cursor = await connection.execute(
        "INSERT INTO private.operations (user_id, operation_id, request_hash)"
        " VALUES (app.current_user_id(), %s, %s) ON CONFLICT DO NOTHING",
        [operation_id, request_hash],
    )
    return cursor.rowcount == 1


async def operation_hash(connection: Connection, operation_id: UUID) -> str:
    cursor = await connection.execute(
        "SELECT request_hash FROM private.operations WHERE operation_id = %s", [operation_id]
    )
    row = await cursor.fetchone()
    assert row is not None  # noqa: S101 - receipts are only removed with the account
    return str(row["request_hash"])


async def lock_day(connection: Connection, local_date: date) -> None:
    """Make concurrent entries of one user for one day wait for each other."""
    await connection.execute(
        "SELECT pg_advisory_xact_lock(hashtextextended(app.current_user_id()::text || %s, 0))",
        [local_date.isoformat()],
    )


async def same_food(
    connection: Connection, local_date: date, food_key: str, excluding: UUID
) -> list[dict[str, Any]]:
    cursor = await connection.execute(
        "SELECT a.id, d.meal FROM app.activities a"
        " JOIN app.food_details d ON d.activity_id = a.id"
        " WHERE a.local_date = %s AND d.food_key = %s AND a.id <> %s ORDER BY a.created_at, a.id",
        [local_date, food_key, excluding],
    )
    return await cursor.fetchall()


async def find(connection: Connection, activity_id: UUID) -> dict[str, Any] | None:
    cursor = await connection.execute(_ACTIVITY + " WHERE a.id = %s", [activity_id])
    return await cursor.fetchone()


async def in_period(connection: Connection, start: date, end: date) -> list[dict[str, Any]]:
    cursor = await connection.execute(
        _ACTIVITY + " WHERE a.local_date >= %s AND a.local_date < %s"
        " ORDER BY a.local_date DESC, a.created_at DESC, a.id",
        [start, end],
    )
    return await cursor.fetchall()


async def history(
    connection: Connection, category: str | None, after: Position | None, limit: int
) -> list[dict[str, Any]]:
    """One page, newest day first. The full sort key makes the order unambiguous."""
    day, created, activity_id = after or (None, None, None)
    cursor = await connection.execute(
        _ACTIVITY + " WHERE (%(category)s::text IS NULL OR a.category = %(category)s)"
        " AND (%(day)s::date IS NULL OR (a.local_date, a.created_at, a.id)"
        " < (%(day)s, %(created)s::timestamptz, %(id)s::uuid))"
        " ORDER BY a.local_date DESC, a.created_at DESC, a.id DESC LIMIT %(limit)s",
        {
            "category": category,
            "day": day,
            "created": created,
            "id": activity_id,
            "limit": limit,
        },
    )
    return await cursor.fetchall()


async def lock_unknown(connection: Connection, ids: list[UUID]) -> list[dict[str, Any]]:
    """Hold entries that still have no result, so only one request recalculates them.

    The locks come first: the entries are then read as the previous holder left them.
    """
    await connection.execute(
        "SELECT id FROM app.activities WHERE id = ANY(%s) ORDER BY id FOR UPDATE", [ids]
    )
    cursor = await connection.execute(
        _ACTIVITY + " WHERE a.id = ANY(%s) AND c.uncomputable IS NOT NULL", [ids]
    )
    return await cursor.fetchall()


async def lock(connection: Connection, activity_id: UUID) -> dict[str, Any] | None:
    cursor = await connection.execute(
        "SELECT category, local_date, timezone, revision FROM app.activities"
        " WHERE id = %s FOR UPDATE",
        [activity_id],
    )
    return await cursor.fetchone()


async def insert(connection: Connection, values: dict[str, Any]) -> bool:
    """False if the ID is already in use."""
    cursor = await connection.execute(
        "INSERT INTO app.activities"
        " (id, user_id, category, local_date, timezone, quantity, unit_code, provenance)"
        " VALUES (%(id)s, app.current_user_id(), %(category)s, %(local_date)s, %(timezone)s,"
        " %(quantity)s, %(unit_code)s, %(provenance)s) ON CONFLICT (id) DO NOTHING",
        values,
    )
    if cursor.rowcount == 0:
        return False
    await connection.execute(_INSERT_DETAILS[values["category"]], values)
    return True


async def replace(connection: Connection, values: dict[str, Any], previous: dict[str, Any]) -> None:
    await connection.execute(
        "INSERT INTO app.activity_revisions (activity_id, user_id, revision, previous)"
        " VALUES (%s, app.current_user_id(), %s, %s)",
        [values["id"], previous.pop("revision"), Jsonb(previous)],
    )
    await connection.execute(
        "UPDATE app.activities SET local_date = %(local_date)s, timezone = %(timezone)s,"
        " quantity = %(quantity)s, unit_code = %(unit_code)s, provenance = %(provenance)s,"
        " revision = revision + 1, updated_at = now() WHERE id = %(id)s",
        values,
    )
    await connection.execute(_UPDATE_DETAILS[values["category"]], values)


async def delete(connection: Connection, activity_id: UUID) -> None:
    await connection.execute("DELETE FROM app.activities WHERE id = %s", [activity_id])


async def save_result(connection: Connection, values: dict[str, Any]) -> None:
    """Store a result as the current one. Earlier results stay (REQ-CALC-007)."""
    await connection.execute(
        "UPDATE app.calculation_runs SET is_current = false"
        " WHERE activity_id = %(activity_id)s AND is_current",
        values,
    )
    await connection.execute(
        "WITH run AS ("
        " INSERT INTO app.calculation_runs"
        " (user_id, activity_id, activity_revision, method_version, factor_set_id)"
        " SELECT user_id, id, revision, %(method_version)s, %(factor_set_id)s"
        " FROM app.activities WHERE id = %(activity_id)s RETURNING id, user_id)"
        " INSERT INTO app.emission_components"
        " (run_id, user_id, component_key, category, local_date, quantity, unit, share,"
        " provenance, factor_version_id, kg_co2e, uncomputable, method)"
        " SELECT id, user_id, %(component_key)s, %(category)s, %(local_date)s,"
        " %(quantity)s, %(unit)s, %(share)s, %(provenance)s, %(factor_version_id)s,"
        " %(kg_co2e)s, %(uncomputable)s, %(method)s"
        " FROM run",
        values,
    )
