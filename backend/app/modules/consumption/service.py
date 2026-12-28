import hashlib
from datetime import UTC, date, datetime
from decimal import Decimal
from fractions import Fraction
from http import HTTPStatus
from typing import Any
from uuid import UUID

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.carbon.calculation import METHOD_VERSION, Provenance, calculate
from app.modules.carbon.food import food_component, food_mass
from app.modules.carbon.units import Quantity, Unit
from app.modules.consumption import repository
from app.modules.consumption.rules import DateProblem, date_problem
from app.modules.consumption.schemas import (
    MAXIMUM_AMOUNT,
    ActivityCreate,
    ActivityFields,
    ActivityList,
    ActivityResponse,
    ActivityUpdate,
    EstimatedResult,
    FactorReference,
    FoodEntryResponse,
    FoodUnit,
    Meal,
    ResultStatus,
    UncomputableReason,
)
from app.modules.science import repository as science
from app.modules.science.service import ActiveFactors, active_factors

MAXIMUM_PERIOD_DAYS = 31


def _invalid(code: str, *path: str) -> AppError:
    return AppError(
        HTTPStatus.UNPROCESSABLE_ENTITY,
        "VALIDATION_ERROR",
        "Some fields are invalid.",
        details={"fields": [{"path": list(path), "code": code}]},
    )


def _not_found() -> AppError:
    return AppError(HTTPStatus.NOT_FOUND, "NOT_FOUND", "The entry was not found.")


def _check_date(local_date: date, timezone: str) -> None:
    problem = date_problem(local_date, timezone, datetime.now(UTC))
    if problem is DateProblem.FUTURE:
        raise _invalid(problem, "body", "local_date")
    if problem is DateProblem.WINDOW_CLOSED:
        raise AppError(
            HTTPStatus.CONFLICT,
            "EDIT_WINDOW_CLOSED",
            "Entries can only be added or changed for the last seven days.",
        )


async def _is_new(connection: Connection, operation_id: UUID, *content: str) -> bool:
    """False for a retry of a change that was already made."""
    digest = hashlib.sha256("\n".join(content).encode()).hexdigest()
    if await repository.start_operation(connection, operation_id, digest):
        return True
    if await repository.operation_hash(connection, operation_id) != digest:
        raise AppError(
            HTTPStatus.CONFLICT,
            "IDEMPOTENCY_CONFLICT",
            "This operation ID was used for a different request.",
        )
    return False


async def _check_double_counting(
    connection: Connection, activity_id: UUID, request: ActivityFields
) -> None:
    """A whole-day total already includes the meals of that day (REQ-FOOD-003)."""
    entry = request.food
    await repository.lock_day(connection, request.local_date)
    for other in await repository.same_food(
        connection, request.local_date, entry.food_key, activity_id
    ):
        if Meal.WHOLE_DAY in (entry.meal, other["meal"]):
            raise AppError(
                HTTPStatus.CONFLICT,
                "DUPLICATE_CONSUMPTION",
                "This food is already logged for this day.",
                details={"existing_activity_id": str(other["id"])},
            )


async def _values(
    connection: Connection, activity_id: UUID, request: ActivityFields
) -> dict[str, Any]:
    entry = request.food
    food = await science.food(connection, entry.food_key)
    if food is None:
        raise _invalid("unknown_food", "body", "food", "food_key")
    if entry.amount > MAXIMUM_AMOUNT[entry.unit]:
        raise _invalid("too_large", "body", "food", "amount")
    in_portions = entry.unit is FoodUnit.PORTION
    if in_portions and food["portion_version_id"] is None:
        raise _invalid("no_portion", "body", "food", "unit")
    # str() gives the number as it was typed; the binary float is not exact.
    amount = Decimal(str(entry.amount))
    unit = Unit.ITEM if in_portions else Unit.GRAM
    mass = food_mass(amount, unit, food["portion_mass_g"])
    return {
        "id": activity_id,
        "local_date": request.local_date,
        "timezone": request.timezone,
        "provenance": request.provenance,
        "quantity": amount,
        "unit_code": entry.unit,
        "food_key": entry.food_key,
        "meal": entry.meal,
        "portion_version_id": food["portion_version_id"] if in_portions else None,
        "mass_g": _decimal(Fraction(mass.amount)),
    }


def _decimal(value: Fraction) -> Decimal:
    return Decimal(value.numerator) / Decimal(value.denominator)


async def _calculate(connection: Connection, row: dict[str, Any], active: ActiveFactors) -> None:
    """Estimate one stored entry and make this its current result."""
    food = await science.food(connection, row["food_key"])
    assert food is not None  # noqa: S101 - guaranteed by the foreign key
    values: dict[str, Any] = {
        "activity_id": row["id"],
        "method_version": METHOD_VERSION,
        "factor_set_id": active.id,
        "component_key": f"food:{row['id']}",
        "local_date": row["local_date"],
        "quantity": row["mass_g"] / 1000,
        "unit": Unit.KILOGRAM,
        "share": 1,
        "provenance": row["provenance"],
        "factor_version_id": None,
        "kg_co2e": None,
        "uncomputable": None,
    }
    if food["factor_key"] is None:
        values["uncomputable"] = UncomputableReason.UNSPECIFIED_FOOD
    elif row["portion_version_id"] is not None and not await science.portion_approved(
        connection, row["portion_version_id"]
    ):
        values["uncomputable"] = UncomputableReason.UNAPPROVED_PORTION
    else:
        result = calculate(
            food_component(
                key=values["component_key"],
                factor_key=food["factor_key"],
                basis=food["basis"],
                mass=Quantity(row["mass_g"], Unit.GRAM),
                provenance=Provenance(row["provenance"]),
            ),
            active.factors,
        )
        if result.kg_co2e is None:
            values["uncomputable"] = UncomputableReason.MISSING_FACTOR
        else:
            values["kg_co2e"] = _decimal(result.kg_co2e)
            values["factor_version_id"] = active.version_ids[food["factor_key"]]
    await repository.save_result(connection, values)


def _response(row: dict[str, Any]) -> ActivityResponse:
    calculated = row["kg_co2e"] is not None
    return ActivityResponse(
        id=row["id"],
        category=row["category"],
        local_date=row["local_date"],
        timezone=row["timezone"],
        provenance=row["provenance"],
        food=FoodEntryResponse(
            food_key=row["food_key"],
            meal=row["meal"],
            amount=row["quantity"],
            unit=row["unit_code"],
            mass_g=row["mass_g"],
        ),
        result=EstimatedResult(
            status=ResultStatus.CALCULATED if calculated else ResultStatus.UNCOMPUTABLE,
            kg_co2e=row["kg_co2e"],
            reason=row["uncomputable"],
            factor=FactorReference(
                key=row["factor_key"],
                version=row["factor_version"],
                source=row["source"],
                geography=row["geography"],
                reference_year=row["reference_year"],
                limitations=row["limitations"],
            )
            if calculated
            else None,
            method_version=row["method_version"],
            calculated_at=row["calculated_at"],
        ),
        revision=row["revision"],
        updated_at=row["updated_at"],
    )


async def _read(connection: Connection, activity_id: UUID) -> ActivityResponse:
    row = await repository.find(connection, activity_id)
    if row is None:
        raise _not_found()
    return _response(row)


async def _save_result_and_read(connection: Connection, values: dict[str, Any]) -> ActivityResponse:
    active = await active_factors(connection)
    await _calculate(connection, values, active)
    return await _read(connection, values["id"])


async def create(connection: Connection, request: ActivityCreate) -> ActivityResponse:
    if not await _is_new(connection, request.operation_id, "create", request.model_dump_json()):
        return await _read(connection, request.id)
    _check_date(request.local_date, request.timezone)
    values = await _values(connection, request.id, request)
    await _check_double_counting(connection, request.id, request)
    if not await repository.insert(connection, values):
        raise AppError(
            HTTPStatus.CONFLICT, "IDEMPOTENCY_CONFLICT", "This entry ID is already in use."
        )
    return await _save_result_and_read(connection, values)


async def _lock_revision(connection: Connection, activity_id: UUID, expected: int) -> date:
    """Hold the entry for a change, and return its date."""
    row = await repository.lock(connection, activity_id)
    if row is None:
        raise _not_found()
    if row["revision"] != expected:
        raise AppError(
            HTTPStatus.CONFLICT,
            "REVISION_CONFLICT",
            "The record has changed.",
            details={"current_revision": row["revision"]},
        )
    local_date: date = row["local_date"]
    return local_date


async def update(
    connection: Connection, activity_id: UUID, request: ActivityUpdate
) -> ActivityResponse:
    if not await _is_new(
        connection, request.operation_id, "update", str(activity_id), request.model_dump_json()
    ):
        return await _read(connection, activity_id)
    current_date = await _lock_revision(connection, activity_id, request.expected_revision)
    # Neither an old entry nor an old date is open to ordinary edits.
    _check_date(min(current_date, request.local_date), request.timezone)
    _check_date(request.local_date, request.timezone)
    values = await _values(connection, activity_id, request)
    await _check_double_counting(connection, activity_id, request)
    before = await _read(connection, activity_id)
    previous = before.model_dump(
        mode="json", include={"local_date", "timezone", "provenance", "food", "revision"}
    )
    await repository.replace(connection, values, previous)
    return await _save_result_and_read(connection, values)


async def delete(
    connection: Connection, activity_id: UUID, operation_id: UUID, expected_revision: int
) -> None:
    if not await _is_new(
        connection, operation_id, "delete", str(activity_id), str(expected_revision)
    ):
        return
    await _lock_revision(connection, activity_id, expected_revision)
    await repository.delete(connection, activity_id)


async def in_period(connection: Connection, start: date, end: date) -> ActivityList:
    days = (end - start).days
    if not 1 <= days <= MAXIMUM_PERIOD_DAYS:
        raise _invalid("invalid_period", "query", "end_date")
    rows = await repository.in_period(connection, start, end)
    waiting = [row for row in rows if row["uncomputable"] is not None]
    if waiting:
        # Entries without a result are tried again once another factor set is in
        # use. A calculated result is never changed here (REQ-CALC-007).
        active = await active_factors(connection)
        outdated = [row for row in waiting if row["factor_set_id"] != active.id]
        for row in outdated:
            await _calculate(connection, row, active)
        if outdated:
            rows = await repository.in_period(connection, start, end)
    return ActivityList(items=[_response(row) for row in rows])
