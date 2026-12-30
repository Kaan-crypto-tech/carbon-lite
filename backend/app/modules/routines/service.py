from http import HTTPStatus
from typing import Any
from uuid import UUID

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.consumption.common import invalid
from app.modules.consumption.operations import is_new_operation
from app.modules.consumption.schemas import Category, FlightResponse, FoodEntry
from app.modules.consumption.service import entry_values
from app.modules.routines import repository
from app.modules.routines.schemas import (
    MAXIMUM_ROUTINES,
    RoutineCreate,
    RoutineFields,
    RoutineList,
    RoutineResponse,
    RoutineTransport,
    RoutineUpdate,
)
from app.modules.science import airports


def _not_found() -> AppError:
    return AppError(HTTPStatus.NOT_FOUND, "NOT_FOUND", "The routine was not found.")


async def _transport(connection: Connection, entry: dict[str, Any]) -> RoutineTransport:
    flight = entry["flight"]
    if flight is not None:
        names = {}
        for end in ("origin", "destination"):
            row = await airports.find(connection, flight[end])
            assert row is not None  # noqa: S101 - checked when saved, and airports are kept
            names[end] = airports.airport(row)
        flight = FlightResponse(**names, cabin=flight["cabin"])
    return RoutineTransport.model_validate(entry | {"flight": flight})


async def _response(connection: Connection, row: dict[str, Any]) -> RoutineResponse:
    is_food = row["category"] == Category.FOOD
    return RoutineResponse(
        id=row["id"],
        name=row["name"],
        category=row["category"],
        provenance=row["provenance"],
        food=FoodEntry.model_validate(row["entry"]) if is_food else None,
        transport=None if is_food else await _transport(connection, row["entry"]),
        weekdays=row["weekdays"],
        revision=row["revision"],
        created_at=row["created_at"],
        updated_at=row["updated_at"],
    )


async def _read(connection: Connection, routine_id: UUID) -> RoutineResponse:
    row = await repository.find(connection, routine_id)
    if row is None:
        raise _not_found()
    return await _response(connection, row)


async def _values(
    connection: Connection, routine_id: UUID, request: RoutineFields
) -> dict[str, Any]:
    # The same checks as for logging, so a routine never offers what would be refused.
    await entry_values(connection, request.food, request.transport)
    entry = request.food or request.transport
    assert entry is not None  # noqa: S101 - guaranteed by the schema
    return {
        "id": routine_id,
        "name": request.name,
        "category": request.entry_category,
        "entry": entry.model_dump(mode="json"),
        "provenance": request.provenance,
        "weekdays": request.weekdays,
    }


async def routines(connection: Connection) -> RoutineList:
    rows = await repository.all_routines(connection)
    return RoutineList(items=[await _response(connection, row) for row in rows])


async def create(connection: Connection, request: RoutineCreate) -> RoutineResponse:
    if not await is_new_operation(
        connection, request.operation_id, "create routine", request.model_dump_json()
    ):
        return await _read(connection, request.id)
    values = await _values(connection, request.id, request)
    if await repository.count_locked(connection) >= MAXIMUM_ROUTINES:
        raise AppError(
            HTTPStatus.CONFLICT,
            "ROUTINE_LIMIT_REACHED",
            "No more routines can be saved.",
            details={"maximum": MAXIMUM_ROUTINES},
        )
    if not await repository.insert(connection, values):
        raise AppError(HTTPStatus.CONFLICT, "IDEMPOTENCY_CONFLICT", "This ID is already in use.")
    return await _read(connection, request.id)


async def _lock_revision(connection: Connection, routine_id: UUID, expected: int) -> dict[str, Any]:
    row = await repository.lock(connection, routine_id)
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
    connection: Connection, routine_id: UUID, request: RoutineUpdate
) -> RoutineResponse:
    if not await is_new_operation(
        connection,
        request.operation_id,
        "update routine",
        str(routine_id),
        request.model_dump_json(),
    ):
        return await _read(connection, routine_id)
    current = await _lock_revision(connection, routine_id, request.expected_revision)
    if current["category"] != request.entry_category:
        raise invalid("category_mismatch", "body", request.entry_category)
    await repository.replace(connection, await _values(connection, routine_id, request))
    return await _read(connection, routine_id)


async def delete(
    connection: Connection, routine_id: UUID, operation_id: UUID, expected_revision: int
) -> None:
    if not await is_new_operation(
        connection, operation_id, "delete routine", str(routine_id), str(expected_revision)
    ):
        return
    await _lock_revision(connection, routine_id, expected_revision)
    await repository.delete(connection, routine_id)
