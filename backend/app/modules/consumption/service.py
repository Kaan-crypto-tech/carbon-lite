from datetime import UTC, date, datetime
from decimal import Decimal
from fractions import Fraction
from http import HTTPStatus
from typing import Any
from uuid import UUID

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.carbon.calculation import METHOD_VERSION, calculate
from app.modules.consumption import food, repository, transport
from app.modules.consumption.common import Outcome, decimal, invalid
from app.modules.consumption.cursor import decode_cursor, encode_cursor
from app.modules.consumption.operations import is_new_operation
from app.modules.consumption.rules import DateProblem, date_problem
from app.modules.consumption.schemas import (
    ActivityCreate,
    ActivityFields,
    ActivityList,
    ActivityPage,
    ActivityResponse,
    ActivityUpdate,
    AlternativeResponse,
    CalculationMethod,
    Category,
    Comparison,
    EstimatedResult,
    FactorReference,
    FlightResponse,
    FoodEntry,
    FoodEntryResponse,
    ResultStatus,
    TransportEntry,
    TransportEntryResponse,
    UncomputableReason,
)
from app.modules.science.airports import airport
from app.modules.science.service import ActiveFactors, active_factors

MAXIMUM_PERIOD_DAYS = 31


def _not_found() -> AppError:
    return AppError(HTTPStatus.NOT_FOUND, "NOT_FOUND", "The entry was not found.")


def _check_date(local_date: date, timezone: str, *, moving: bool = False) -> None:
    """`moving` judges the day an entry leaves, which only has to be recent."""
    problem = date_problem(local_date, timezone, datetime.now(UTC))
    if problem is DateProblem.FUTURE and not moving:
        raise invalid(problem, "body", "local_date")
    if problem is DateProblem.WINDOW_CLOSED:
        raise AppError(
            HTTPStatus.CONFLICT,
            "EDIT_WINDOW_CLOSED",
            "Entries can only be added or changed for the last seven days.",
        )


async def _calculate(connection: Connection, row: dict[str, Any], active: ActiveFactors) -> None:
    """Estimate one stored entry and make this its current result."""
    key = f"{row['category']}:{row['id']}"
    if row["category"] == Category.FOOD:
        outcome = await food.outcome(connection, row, key)
    else:
        outcome = await transport.outcome(connection, row, key)
    values: dict[str, Any] = {
        "activity_id": row["id"],
        "category": row["category"],
        "method_version": METHOD_VERSION,
        "factor_set_id": active.id,
        "component_key": key,
        "local_date": row["local_date"],
        "quantity": decimal(Fraction(outcome.quantity.amount)),
        "unit": outcome.quantity.unit,
        "share": decimal(outcome.share),
        "provenance": row["provenance"],
        "factor_version_id": None,
        "kg_co2e": None,
        "uncomputable": None,
        "method": outcome.method,
    }
    if outcome.method is CalculationMethod.NO_OPERATIONAL_EMISSIONS:
        values["kg_co2e"] = Decimal(0)
    else:
        values |= _estimate(outcome, active)
    other = (
        await transport.scenario(connection, row, key)
        if row["category"] == Category.TRANSPORT
        else None
    )
    scenario = (
        {"alternative": row["alternative"]} | _estimate(other, active)
        if other is not None
        else None
    )
    await repository.save_result(connection, values, scenario)


def _estimate(outcome: Outcome, active: ActiveFactors) -> dict[str, Any]:
    """Emissions with their factor, or the reason why there are none."""
    unknown: dict[str, Any] = {"kg_co2e": None, "factor_version_id": None}
    if outcome.component is None:
        return unknown | {"uncomputable": outcome.uncomputable}
    result = calculate(outcome.component, active.factors)
    if result.kg_co2e is None:
        return unknown | {"uncomputable": UncomputableReason.MISSING_FACTOR}
    return {
        "kg_co2e": decimal(result.kg_co2e),
        "factor_version_id": active.version_ids[outcome.component.factor_key],
        "uncomputable": None,
    }


async def entry_values(
    connection: Connection, entry: FoodEntry | None, trip: TransportEntry | None
) -> dict[str, Any]:
    """Check an entry against the reference data and return its details."""
    if entry is not None:
        return await food.values(connection, entry)
    assert trip is not None  # noqa: S101 - guaranteed by the schema
    return await transport.values(connection, trip)


async def _values(
    connection: Connection, activity_id: UUID, request: ActivityFields
) -> dict[str, Any]:
    values: dict[str, Any] = {
        "id": activity_id,
        "category": request.entry_category,
        "local_date": request.local_date,
        "timezone": request.timezone,
        "provenance": request.provenance,
    }
    return values | await entry_values(connection, request.food, request.transport)


def _factor(row: dict[str, Any], prefix: str = "") -> FactorReference:
    return FactorReference(
        key=row[f"{prefix}factor_key"],
        version=row[f"{prefix}factor_version"],
        source=row[f"{prefix}source"],
        geography=row[f"{prefix}geography"],
        reference_year=row[f"{prefix}reference_year"],
        limitations=row[f"{prefix}limitations"],
    )


def _comparison(row: dict[str, Any]) -> Comparison | None:
    if row["alternative_run_id"] is None:
        return None
    calculated = row["alternative_kg_co2e"] is not None
    return Comparison(
        status=ResultStatus.CALCULATED if calculated else ResultStatus.UNCOMPUTABLE,
        kg_co2e=row["alternative_kg_co2e"],
        reason=row["alternative_uncomputable"],
        factor=_factor(row, "alternative_") if calculated else None,
    )


def _response(row: dict[str, Any]) -> ActivityResponse:
    calculated = row["kg_co2e"] is not None
    by_factor = row["method"] == CalculationMethod.EMISSION_FACTOR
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
        )
        if row["category"] == Category.FOOD
        else None,
        transport=TransportEntryResponse(
            mode=row["mode"],
            distance_km=row["distance_km"],
            fuel=row["fuel"],
            consumption=row["consumption"],
            occupants=row["occupants"],
            flight=FlightResponse(
                origin=airport(row, "origin_"),
                destination=airport(row, "destination_"),
                cabin=row["cabin"],
            )
            if row["cabin"] is not None
            else None,
            instead_of=AlternativeResponse(
                mode=row["alternative"],
                fuel=row["alternative_fuel"],
                consumption=row["alternative_consumption"],
            )
            if row["alternative"] is not None
            else None,
        )
        if row["category"] == Category.TRANSPORT
        else None,
        result=EstimatedResult(
            status=ResultStatus.CALCULATED if calculated else ResultStatus.UNCOMPUTABLE,
            method=row["method"],
            kg_co2e=row["kg_co2e"],
            reason=row["uncomputable"],
            factor=_factor(row) if calculated and by_factor else None,
            method_version=row["method_version"],
            calculated_at=row["calculated_at"],
        ),
        comparison=_comparison(row),
        routine_id=row["routine_id"],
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


async def _check_routine(connection: Connection, routine_id: UUID, local_date: date) -> None:
    """A routine is answered once a day, also by two taps at the same moment."""
    if not await repository.lock_routine(connection, routine_id):
        raise invalid("unknown_routine", "body", "routine_id")
    existing = await repository.logged_routine(connection, routine_id, local_date)
    if existing is not None:
        raise AppError(
            HTTPStatus.CONFLICT,
            "ROUTINE_ALREADY_LOGGED",
            "This routine is already logged for this day.",
            details={"existing_activity_id": str(existing)},
        )


async def create(connection: Connection, request: ActivityCreate) -> ActivityResponse:
    if not await is_new_operation(
        connection, request.operation_id, "create", request.model_dump_json()
    ):
        return await _read(connection, request.id)
    _check_date(request.local_date, request.timezone)
    values = await _values(connection, request.id, request)
    if request.food is not None:
        await food.check_double_counting(connection, request.id, request.local_date, request.food)
    if request.routine_id is not None:
        await _check_routine(connection, request.routine_id, request.local_date)
    values["routine_id"] = request.routine_id
    if not await repository.insert(connection, values):
        raise AppError(
            HTTPStatus.CONFLICT, "IDEMPOTENCY_CONFLICT", "This entry ID is already in use."
        )
    return await _save_result_and_read(connection, values)


async def _lock_revision(
    connection: Connection, activity_id: UUID, expected: int
) -> dict[str, Any]:
    """Hold the entry for a change, and return its category and date."""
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
    return row


async def update(
    connection: Connection, activity_id: UUID, request: ActivityUpdate
) -> ActivityResponse:
    if not await is_new_operation(
        connection, request.operation_id, "update", str(activity_id), request.model_dump_json()
    ):
        return await _read(connection, activity_id)
    current = await _lock_revision(connection, activity_id, request.expected_revision)
    if current["category"] != request.entry_category:
        raise invalid("category_mismatch", "body", request.entry_category)
    if request.local_date == current["local_date"]:
        # The entry keeps the calendar it was logged with. After a journey the
        # new time zone could otherwise call the same day "tomorrow".
        request = request.model_copy(update={"timezone": current["timezone"]})
    else:
        # Neither an old entry nor an old date is open to ordinary edits.
        _check_date(current["local_date"], current["timezone"], moving=True)
    _check_date(request.local_date, request.timezone)
    values = await _values(connection, activity_id, request)
    if request.food is not None:
        await food.check_double_counting(connection, activity_id, request.local_date, request.food)
    before = await _read(connection, activity_id)
    previous = before.model_dump(
        mode="json",
        include={"local_date", "timezone", "provenance", "food", "transport", "revision"},
        exclude_none=True,
    )
    await repository.replace(connection, values, previous)
    return await _save_result_and_read(connection, values)


async def delete(
    connection: Connection, activity_id: UUID, operation_id: UUID, expected_revision: int
) -> None:
    if not await is_new_operation(
        connection, operation_id, "delete", str(activity_id), str(expected_revision)
    ):
        return
    await _lock_revision(connection, activity_id, expected_revision)
    await repository.delete(connection, activity_id)


async def rows_in_period(connection: Connection, start: date, end: date) -> list[dict[str, Any]]:
    """Stored entries with their current results, newest first."""
    days = (end - start).days
    if not 1 <= days <= MAXIMUM_PERIOD_DAYS:
        raise invalid("invalid_period", "query", "end_date")
    rows = await repository.in_period(connection, start, end)
    if await _retry_unknown(connection, rows):
        rows = await repository.in_period(connection, start, end)
    return rows


async def _retry_unknown(connection: Connection, rows: list[dict[str, Any]]) -> bool:
    """Try entries without a result again once another factor set is in use.

    A calculated result is never changed here (REQ-CALC-007). True if the rows
    have to be read again.
    """
    waiting = [row for row in rows if row["uncomputable"] or row["alternative_uncomputable"]]
    if not waiting:
        return False
    active = await active_factors(connection)
    outdated = [row["id"] for row in waiting if row["factor_set_id"] != active.id]
    if not outdated:
        return False
    # Home and the log load together. Without the locks both would store a result.
    for row in await repository.lock_unknown(connection, outdated):
        if row["factor_set_id"] != active.id:
            await _calculate(connection, row, active)
    return True


async def in_period(connection: Connection, start: date, end: date) -> ActivityList:
    rows = await rows_in_period(connection, start, end)
    return ActivityList(items=[_response(row) for row in rows])


async def history(
    connection: Connection, category: Category | None, cursor: str | None, limit: int
) -> ActivityPage:
    """All entries of any age, one page at a time (API-003)."""
    after = decode_cursor(cursor, category) if cursor is not None else None
    # One more than asked for shows whether another page follows.
    rows = await repository.history(connection, category, after, limit + 1)
    if await _retry_unknown(connection, rows):
        rows = await repository.history(connection, category, after, limit + 1)
    page = rows[:limit]
    more = len(rows) > limit
    last = page[-1] if more else None
    return ActivityPage(
        items=[_response(row) for row in page],
        next_cursor=encode_cursor(category, (last["local_date"], last["created_at"], last["id"]))
        if last is not None
        else None,
    )
