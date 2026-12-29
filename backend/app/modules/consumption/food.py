"""Food entries (METHODOLOGY.md, section 4)."""

from datetime import date
from fractions import Fraction
from http import HTTPStatus
from typing import Any
from uuid import UUID

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.carbon.calculation import Provenance
from app.modules.carbon.food import food_component, food_mass
from app.modules.carbon.units import Quantity, Unit
from app.modules.consumption import repository
from app.modules.consumption.common import Outcome, decimal, exact, invalid
from app.modules.consumption.schemas import (
    MAXIMUM_AMOUNT,
    FoodEntry,
    FoodUnit,
    Meal,
    UncomputableReason,
)
from app.modules.science import repository as science


async def values(connection: Connection, entry: FoodEntry) -> dict[str, Any]:
    food = await science.food(connection, entry.food_key)
    if food is None:
        raise invalid("unknown_food", "body", "food", "food_key")
    if entry.amount > MAXIMUM_AMOUNT[entry.unit]:
        raise invalid("too_large", "body", "food", "amount")
    in_portions = entry.unit is FoodUnit.PORTION
    if in_portions and food["portion_version_id"] is None:
        raise invalid("no_portion", "body", "food", "unit")
    amount = exact(entry.amount)
    mass = food_mass(amount, Unit.ITEM if in_portions else Unit.GRAM, food["portion_mass_g"])
    return {
        "quantity": amount,
        "unit_code": entry.unit,
        "food_key": entry.food_key,
        "meal": entry.meal,
        "portion_version_id": food["portion_version_id"] if in_portions else None,
        "mass_g": decimal(Fraction(mass.amount)),
    }


async def check_double_counting(
    connection: Connection, activity_id: UUID, local_date: date, entry: FoodEntry
) -> None:
    """A whole-day total already includes the meals of that day (REQ-FOOD-003)."""
    await repository.lock_day(connection, local_date)
    for other in await repository.same_food(connection, local_date, entry.food_key, activity_id):
        if Meal.WHOLE_DAY in (entry.meal, other["meal"]):
            raise AppError(
                HTTPStatus.CONFLICT,
                "DUPLICATE_CONSUMPTION",
                "This food is already logged for this day.",
                details={"existing_activity_id": str(other["id"])},
            )


async def outcome(connection: Connection, row: dict[str, Any], key: str) -> Outcome:
    food = await science.food(connection, row["food_key"])
    assert food is not None  # noqa: S101 - guaranteed by the foreign key
    mass = Quantity(row["mass_g"], Unit.GRAM)
    stored = Outcome(quantity=mass.to(Unit.KILOGRAM))
    if food["factor_key"] is None:
        return Outcome(stored.quantity, uncomputable=UncomputableReason.UNSPECIFIED_FOOD)
    if row["portion_version_id"] is not None and not await science.portion_approved(
        connection, row["portion_version_id"]
    ):
        return Outcome(stored.quantity, uncomputable=UncomputableReason.UNAPPROVED_PORTION)
    return Outcome(
        stored.quantity,
        component=food_component(
            key=key,
            factor_key=food["factor_key"],
            basis=food["basis"],
            mass=mass,
            provenance=Provenance(row["provenance"]),
        ),
    )
