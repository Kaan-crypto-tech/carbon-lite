"""Trips (METHODOLOGY.md, section 5)."""

from decimal import Decimal
from fractions import Fraction
from typing import Any

from app.core.database import Connection
from app.modules.carbon.calculation import Component, Provenance, share_of
from app.modules.carbon.transport import (
    car_component,
    fuel_used,
    great_circle_km,
    passenger_component,
    vehicle_component,
)
from app.modules.carbon.units import Quantity, Unit
from app.modules.consumption.common import Outcome, exact, invalid
from app.modules.consumption.schemas import (
    Alternative,
    CalculationMethod,
    TransportEntry,
    UncomputableReason,
)
from app.modules.science import airports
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
        await _check_fuel(connection, entry, "body", "transport")
        if occupants is None:
            raise invalid("missing", "body", "transport", "occupants")
    elif mode["kind"] == "vehicle":
        _not_applicable(entry, "fuel", "consumption")
        occupants = occupants or 1
    else:
        _not_applicable(entry, "fuel", "consumption", "occupants")
    if occupants is not None and occupants > mode["max_occupants"]:
        raise invalid("out_of_range", "body", "transport", "occupants")
    if mode["kind"] == "flight":
        flight, distance = await _flight(connection, entry)
    else:
        _not_applicable(entry, "flight")
        if entry.distance_km is None:
            raise invalid("missing", "body", "transport", "distance_km")
        flight, distance = _NO_FLIGHT, exact(entry.distance_km)
    if mode["kind"] == "active" and entry.instead_of is not None:
        alternative = await _alternative(connection, entry.instead_of)
    else:
        _not_applicable(entry, "instead_of")
        alternative = _NO_ALTERNATIVE
    return {
        "quantity": distance,
        "unit_code": "km",
        "mode": entry.mode,
        "distance_km": distance,
        "fuel": entry.fuel,
        "consumption": None if entry.consumption is None else exact(entry.consumption),
        "occupants": occupants,
        **flight,
        **alternative,
    }


async def _check_fuel(
    connection: Connection, entry: TransportEntry | Alternative, *path: str
) -> None:
    if entry.fuel is None:
        raise invalid("missing", *path, "fuel")
    fuel = await science.fuel(connection, entry.fuel)
    if fuel is None:
        raise invalid("unknown_fuel", *path, "fuel")
    low, high = CONSUMPTION_RANGE[fuel["consumption_unit"]]
    if entry.consumption is not None and not low <= entry.consumption <= high:
        raise invalid("out_of_range", *path, "consumption")


_NO_FLIGHT: dict[str, Any] = {"origin": None, "destination": None, "cabin": None}


async def _flight(connection: Connection, entry: TransportEntry) -> tuple[dict[str, Any], Decimal]:
    path = ("body", "transport", "flight")
    # A typed distance could contradict the airports.
    _not_applicable(entry, "distance_km")
    flight = entry.flight
    if flight is None:
        raise invalid("missing", *path)
    origin = await airports.find(connection, flight.origin)
    if origin is None:
        raise invalid("unknown_airport", *path, "origin")
    destination = await airports.find(connection, flight.destination)
    if destination is None:
        raise invalid("unknown_airport", *path, "destination")
    if flight.origin == flight.destination:
        raise invalid("same_airport", *path, "destination")
    cabin = await science.cabin(connection, flight.cabin)
    if cabin is None:
        raise invalid("unknown_cabin", *path, "cabin")
    domestic = origin["country_code"] == destination["country_code"]
    if domestic and cabin["domestic_factor_key"] is None:
        raise invalid("not_applicable", *path, "cabin")
    distance = great_circle_km(
        (origin["latitude"], origin["longitude"]),
        (destination["latitude"], destination["longitude"]),
    )
    return {
        "origin": flight.origin,
        "destination": flight.destination,
        "cabin": flight.cabin,
        "origin_country_code": origin["country_code"],
        "destination_country_code": destination["country_code"],
    }, distance


_NO_ALTERNATIVE: dict[str, Any] = {
    "alternative": None,
    "alternative_fuel": None,
    "alternative_consumption": None,
}


async def _alternative(connection: Connection, entry: Alternative) -> dict[str, Any]:
    path = ("body", "transport", "instead_of")
    mode = await science.mode(connection, entry.mode)
    if mode is None or not mode["comparable"]:
        raise invalid("unknown_mode", *path, "mode")
    if mode["kind"] == "car":
        await _check_fuel(connection, entry, *path)
    else:
        for field in ("fuel", "consumption"):
            if getattr(entry, field) is not None:
                raise invalid("not_applicable", *path, field)
    return {
        "alternative": entry.mode,
        "alternative_fuel": entry.fuel,
        "alternative_consumption": None if entry.consumption is None else exact(entry.consumption),
    }


async def scenario(connection: Connection, row: dict[str, Any], key: str) -> Outcome | None:
    """The same distance, travelled alone the other way (REQ-TRANS-007)."""
    if row["alternative"] is None:
        return None
    return await outcome(
        connection,
        {
            "mode": row["alternative"],
            "distance_km": row["distance_km"],
            "fuel": row["alternative_fuel"],
            "consumption": row["alternative_consumption"],
            "occupants": 1,
            "provenance": row["provenance"],
        },
        f"scenario:{key}",
    )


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
    if kind == "flight":
        component = await _flight_component(connection, row, key, provenance)
        return Outcome(
            Quantity(distance, Unit.PASSENGER_KILOMETRE), share=component.share, component=component
        )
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


async def _flight_component(
    connection: Connection, row: dict[str, Any], key: str, provenance: Provenance
) -> Component:
    cabin = await science.cabin(connection, row["cabin"])
    assert cabin is not None  # noqa: S101 - guaranteed by the foreign key
    domestic = row["origin_country_code"] == row["destination_country_code"]
    factor_key = cabin["domestic_factor_key" if domestic else "international_factor_key"]
    assert factor_key is not None  # noqa: S101 - refused when the flight was logged
    return passenger_component(
        key=key, factor_key=factor_key, distance_km=row["distance_km"], provenance=provenance
    )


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
