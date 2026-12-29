"""Trips (METHODOLOGY.md, section 5)."""

from fractions import Fraction
from typing import Any

from app.core.database import Connection
from app.modules.carbon.calculation import Provenance, share_of
from app.modules.carbon.transport import (
    car_component,
    fuel_used,
    passenger_component,
    vehicle_component,
)
from app.modules.carbon.units import Quantity, Unit
from app.modules.consumption.common import Outcome, exact, invalid
from app.modules.consumption.schemas import (
    CalculationMethod,
    TransportEntry,
    UncomputableReason,
)
from app.modules.science import transport as science

# The same ranges as the onboarding survey (onboarding_v1.json).
CONSUMPTION_RANGE = {"L_per_100km": (1, 40), "kWh_per_100km": (5, 60)}


def _not_applicable(entry: TransportEntry, *fields: str) -> None:
    for field in fields:
        if getattr(entry, field) is not None:
            raise invalid("not_applicable", "body", "transport", field)


async def values(connection: Connection, entry: TransportEntry) -> dict[str, Any]:
    mode = await science.mode(connection, entry.mode)
    if mode is None:
        raise invalid("unknown_mode", "body", "transport", "mode")
    occupants = entry.occupants
    if mode["kind"] == "car":
        if entry.fuel is None:
            raise invalid("missing", "body", "transport", "fuel")
        fuel = await science.fuel(connection, entry.fuel)
        if fuel is None:
            raise invalid("unknown_fuel", "body", "transport", "fuel")
        if occupants is None:
            raise invalid("missing", "body", "transport", "occupants")
        low, high = CONSUMPTION_RANGE[fuel["consumption_unit"]]
        if entry.consumption is not None and not low <= entry.consumption <= high:
            raise invalid("out_of_range", "body", "transport", "consumption")
    elif mode["kind"] == "vehicle":
        _not_applicable(entry, "fuel", "consumption")
        occupants = occupants or 1
    else:
        _not_applicable(entry, "fuel", "consumption", "occupants")
    if occupants is not None and occupants > mode["max_occupants"]:
        raise invalid("out_of_range", "body", "transport", "occupants")
    distance = exact(entry.distance_km)
    return {
        "quantity": distance,
        "unit_code": "km",
        "mode": entry.mode,
        "distance_km": distance,
        "fuel": entry.fuel,
        "consumption": None if entry.consumption is None else exact(entry.consumption),
        "occupants": occupants,
    }


async def outcome(connection: Connection, row: dict[str, Any], key: str) -> Outcome:
    mode = await science.mode(connection, row["mode"])
    assert mode is not None  # noqa: S101 - guaranteed by the foreign key
    distance = row["distance_km"]
    provenance = Provenance(row["provenance"])
    kind = mode["kind"]
    if kind == "active":
        return Outcome(
            Quantity(distance, Unit.KILOMETRE),
            method=CalculationMethod.NO_OPERATIONAL_EMISSIONS,
        )
    if kind == "car":
        return await _car(connection, row, key, provenance)
    if mode["factor_key"] is None:
        return Outcome(
            Quantity(distance, Unit.KILOMETRE), uncomputable=UncomputableReason.UNSUPPORTED_MODE
        )
    if kind == "vehicle":
        component = vehicle_component(
            key=key,
            factor_key=mode["factor_key"],
            distance_km=distance,
            riders=row["occupants"],
            provenance=provenance,
        )
    else:
        component = passenger_component(
            key=key, factor_key=mode["factor_key"], distance_km=distance, provenance=provenance
        )
    assert component.quantity is not None  # noqa: S101 - always set for a trip
    return Outcome(component.quantity, share=component.share, component=component)


async def _car(
    connection: Connection, row: dict[str, Any], key: str, provenance: Provenance
) -> Outcome:
    fuel = await science.fuel(connection, row["fuel"])
    assert fuel is not None  # noqa: S101 - guaranteed by the foreign key
    share: Fraction = share_of(1, row["occupants"])
    if fuel["factor_key"] is None:
        # The display shows energy taken from the battery; the grid supplied more.
        # Without a sourced charging efficiency there is no supported value (MET-015).
        return Outcome(
            Quantity(row["distance_km"], Unit.KILOMETRE),
            share=share,
            uncomputable=UncomputableReason.MISSING_CHARGING_EFFICIENCY,
        )
    if row["consumption"] is None:
        return Outcome(
            Quantity(row["distance_km"], Unit.KILOMETRE),
            share=share,
            uncomputable=UncomputableReason.MISSING_FUEL_CONSUMPTION,
        )
    component = car_component(
        key=key,
        factor_key=fuel["factor_key"],
        distance_km=row["distance_km"],
        litres_per_100_km=row["consumption"],
        occupants=row["occupants"],
        provenance=provenance,
    )
    return Outcome(
        fuel_used(row["distance_km"], row["consumption"]), share=share, component=component
    )
