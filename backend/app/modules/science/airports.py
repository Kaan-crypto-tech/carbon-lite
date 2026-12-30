"""Airports: reference data, search and names for display."""

import unicodedata
from typing import Any

from app.core.database import Connection
from app.modules.science.schemas import Airport, AirportList

MAXIMUM_RESULTS = 20


def fold(text: str) -> str:
    """Lower case without accents, so "izmir", "IZMIR" and "İzmir" are the same."""
    decomposed = unicodedata.normalize("NFKD", text.replace("ı", "i"))  # noqa: RUF001
    plain = "".join(c for c in decomposed if not unicodedata.combining(c)).lower()
    return " ".join("".join(c if c.isalnum() else " " for c in plain).split())


def airport(row: dict[str, Any], prefix: str = "") -> Airport:
    return Airport(
        iata=row[f"{prefix}iata"],
        name=row[f"{prefix}name"],
        city=row[f"{prefix}city"],
        region=row[f"{prefix}region"],
        country_code=row[f"{prefix}country_code"],
    )


async def find(connection: Connection, iata: str) -> dict[str, Any] | None:
    cursor = await connection.execute("SELECT * FROM science.airports WHERE iata = %s", [iata])
    return await cursor.fetchone()


async def search(connection: Connection, query: str) -> AirportList:
    """Airports that have every word of the query, the exact code first."""
    words = fold(query).split()
    if not words:
        return AirportList(items=[])
    # fold() leaves only letters and digits, so no word holds a LIKE wildcard.
    cursor = await connection.execute(
        "SELECT * FROM science.airports WHERE search_text LIKE ALL(%(patterns)s)"
        " ORDER BY iata = %(code)s DESC, (' ' || search_text) LIKE ANY(%(starts)s) DESC,"
        " size DESC, name, iata LIMIT %(limit)s",
        {
            "patterns": [f"%{word}%" for word in words],
            "starts": [f"% {word}%" for word in words],
            "code": "".join(words).upper(),
            "limit": MAXIMUM_RESULTS,
        },
    )
    return AirportList(items=[airport(row) for row in await cursor.fetchall()])
