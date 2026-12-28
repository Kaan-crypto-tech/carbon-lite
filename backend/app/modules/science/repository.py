"""Reference data. It is the same for every user and read-only for the API."""

from typing import Any

from app.core.database import Connection

# The newest version of the portion each food refers to.
_FOODS = """
SELECT f.key, f.group_key, f.name_tr, f.name_en, f.basis, f.factor_key,
       p.id AS portion_version_id, p.mass_g AS portion_mass_g
FROM science.foods f
LEFT JOIN LATERAL (
  SELECT id, mass_g FROM science.portion_versions
  WHERE portion_key = f.portion_key ORDER BY version DESC LIMIT 1
) p ON true
"""


async def food_groups(connection: Connection) -> list[dict[str, Any]]:
    cursor = await connection.execute(
        "SELECT key, name_tr, name_en FROM science.food_groups ORDER BY sort_order"
    )
    return await cursor.fetchall()


async def foods(connection: Connection) -> list[dict[str, Any]]:
    cursor = await connection.execute(_FOODS + " ORDER BY f.sort_order")
    return await cursor.fetchall()


async def food(connection: Connection, key: str) -> dict[str, Any] | None:
    cursor = await connection.execute(_FOODS + " WHERE f.key = %s", [key])
    return await cursor.fetchone()


async def portion_approved(connection: Connection, portion_version_id: object) -> bool:
    cursor = await connection.execute(
        "SELECT approved_on IS NOT NULL AS approved FROM science.portion_versions WHERE id = %s",
        [portion_version_id],
    )
    row = await cursor.fetchone()
    return row is not None and bool(row["approved"])


async def active_factor_set(connection: Connection) -> dict[str, Any] | None:
    """The set in use, or None if no set is in use."""
    cursor = await connection.execute(
        "SELECT s.id, s.key FROM"
        " (SELECT factor_set_id FROM science.factor_set_activations ORDER BY id DESC LIMIT 1) a"
        " JOIN science.factor_sets s ON s.id = a.factor_set_id"
    )
    return await cursor.fetchone()


async def factors(connection: Connection, factor_set_id: object) -> list[dict[str, Any]]:
    cursor = await connection.execute(
        "SELECT f.*, s.title AS source, s.license"
        " FROM science.factor_set_members m"
        " JOIN science.factor_versions f ON f.id = m.factor_version_id"
        " JOIN science.sources s ON s.id = f.source_id"
        " WHERE m.factor_set_id = %s",
        [factor_set_id],
    )
    return await cursor.fetchall()
