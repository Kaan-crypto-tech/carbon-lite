"""Queries for rows that belong to the user of the current transaction.

Row level security limits every statement to that user.
"""

from typing import Any, Literal, LiteralString

from psycopg import sql

from app.core.database import Connection

type Table = Literal["profiles", "preferences"]

_COLUMNS: dict[Table, tuple[LiteralString, ...]] = {
    "profiles": ("language", "country_code", "city", "timezone", "age_band"),
    "preferences": ("theme", "reminder_enabled", "reminder_weekday", "reminder_time"),
}


def _returned(table: Table) -> sql.Composed:
    return sql.SQL(", ").join(map(sql.Identifier, (*_COLUMNS[table], "revision", "updated_at")))


def _check_columns(table: Table, values: dict[str, Any]) -> None:
    unknown = values.keys() - set(_COLUMNS[table])
    if unknown:
        raise ValueError(f"unknown columns for {table}: {sorted(unknown)}")


async def find(connection: Connection, table: Table) -> dict[str, Any] | None:
    cursor = await connection.execute(
        sql.SQL("SELECT {} FROM {}").format(_returned(table), sql.Identifier("app", table))
    )
    return await cursor.fetchone()


async def insert(
    connection: Connection, table: Table, values: dict[str, Any]
) -> dict[str, Any] | None:
    """Return None if the row already exists."""
    _check_columns(table, values)
    cursor = await connection.execute(
        sql.SQL(
            "INSERT INTO {} ({}) VALUES ({}) ON CONFLICT (user_id) DO NOTHING RETURNING {}"
        ).format(
            sql.Identifier("app", table),
            sql.SQL(", ").join(map(sql.Identifier, ("user_id", *values))),
            sql.SQL(", ").join(
                [sql.SQL("app.current_user_id()"), *[sql.Placeholder()] * len(values)]
            ),
            _returned(table),
        ),
        list(values.values()),
    )
    return await cursor.fetchone()


async def update(
    connection: Connection, table: Table, values: dict[str, Any], expected_revision: int
) -> dict[str, Any] | None:
    """Return None if the row is missing or has another revision."""
    _check_columns(table, values)
    assignments = [
        sql.SQL("{} = {}").format(sql.Identifier(name), sql.Placeholder()) for name in values
    ]
    cursor = await connection.execute(
        sql.SQL(
            "UPDATE {} SET {} WHERE user_id = app.current_user_id() AND revision = {} RETURNING {}"
        ).format(
            sql.Identifier("app", table),
            sql.SQL(", ").join(
                [*assignments, sql.SQL("revision = revision + 1"), sql.SQL("updated_at = now()")]
            ),
            sql.Placeholder(),
            _returned(table),
        ),
        [*values.values(), expected_revision],
    )
    return await cursor.fetchone()
