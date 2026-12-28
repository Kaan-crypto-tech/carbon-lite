"""Transport reference data and the catalog built from it."""

from typing import Any

from app.core.database import Connection
from app.modules.science.schemas import (
    CarFuel,
    LocalizedName,
    TransportCatalog,
    TransportMode,
)
from app.modules.science.service import ActiveFactors


async def modes(connection: Connection) -> list[dict[str, Any]]:
    cursor = await connection.execute("SELECT * FROM science.transport_modes ORDER BY sort_order")
    return await cursor.fetchall()


async def fuels(connection: Connection) -> list[dict[str, Any]]:
    cursor = await connection.execute("SELECT * FROM science.car_fuels ORDER BY sort_order")
    return await cursor.fetchall()


async def mode(connection: Connection, key: str) -> dict[str, Any] | None:
    cursor = await connection.execute("SELECT * FROM science.transport_modes WHERE key = %s", [key])
    return await cursor.fetchone()


async def fuel(connection: Connection, key: str) -> dict[str, Any] | None:
    cursor = await connection.execute("SELECT * FROM science.car_fuels WHERE key = %s", [key])
    return await cursor.fetchone()


def _name(row: dict[str, Any]) -> LocalizedName:
    return LocalizedName(tr=row["name_tr"], en=row["name_en"])


def _has_factor(active: ActiveFactors, key: str | None) -> bool:
    return key is not None and active.factors.get(key) is not None


async def catalog(connection: Connection, active: ActiveFactors) -> TransportCatalog:
    car_fuels = [
        CarFuel(
            key=row["key"],
            name=_name(row),
            consumption_unit=row["consumption_unit"],
            calculable=_has_factor(active, row["factor_key"]),
        )
        for row in await fuels(connection)
    ]
    return TransportCatalog(
        modes=[
            TransportMode(
                key=row["key"],
                name=_name(row),
                kind=row["kind"],
                max_occupants=row["max_occupants"],
                fuels=car_fuels if row["kind"] == "car" else None,
                calculable=row["kind"] == "active"
                or (row["kind"] == "car" and any(f.calculable for f in car_fuels))
                or _has_factor(active, row["factor_key"]),
            )
            for row in await modes(connection)
        ]
    )
