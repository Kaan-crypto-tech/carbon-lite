from datetime import date
from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Query

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.errors import ErrorResponse
from app.core.schemas import AUTHENTICATED_RESPONSES, CONFLICT_RESPONSE
from app.modules.consumption import service
from app.modules.consumption.schemas import (
    ActivityCreate,
    ActivityList,
    ActivityPage,
    ActivityResponse,
    ActivityUpdate,
    Category,
)

router = APIRouter(
    prefix="/v1/consumption", tags=["consumption"], responses=AUTHENTICATED_RESPONSES
)
_NOT_FOUND: dict[int | str, dict[str, Any]] = {404: {"model": ErrorResponse}}


@router.post("", status_code=201, responses=CONFLICT_RESPONSE | _NOT_FOUND)
async def create_activity(
    request: ActivityCreate,
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> ActivityResponse:
    """Log a food for today or one of the seven days before it."""
    async with database.user_transaction(principal) as connection:
        return await service.create(connection, request)


@router.get("")
async def list_activities(
    start_date: date,
    end_date: Annotated[date, Query(description="Exclusive. At most 31 days after the start.")],
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> ActivityList:
    """The user's entries in a period, newest first."""
    async with database.user_transaction(principal) as connection:
        return await service.in_period(connection, start_date, end_date)


@router.get("/history")
async def list_history(
    principal: CurrentPrincipal,
    database: CurrentDatabase,
    category: Category | None = None,
    cursor: Annotated[str | None, Query(max_length=300)] = None,
    limit: Annotated[int, Query(ge=1, le=100)] = 50,
) -> ActivityPage:
    """All of the user's entries, however old, newest day first."""
    async with database.user_transaction(principal) as connection:
        return await service.history(connection, category, cursor, limit)


@router.patch("/{activity_id}", responses=CONFLICT_RESPONSE | _NOT_FOUND)
async def update_activity(
    activity_id: UUID,
    request: ActivityUpdate,
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> ActivityResponse:
    """Correct an entry of the last seven days and calculate it again."""
    async with database.user_transaction(principal) as connection:
        return await service.update(connection, activity_id, request)


@router.delete("/{activity_id}", status_code=204, responses=CONFLICT_RESPONSE | _NOT_FOUND)
async def delete_activity(
    activity_id: UUID,
    operation_id: UUID,
    expected_revision: Annotated[int, Query(ge=1)],
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> None:
    """Delete an entry of any age, with its history and results."""
    async with database.user_transaction(principal) as connection:
        await service.delete(connection, activity_id, operation_id, expected_revision)
