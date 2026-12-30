from typing import Annotated, Any
from uuid import UUID

from fastapi import APIRouter, Query

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.errors import ErrorResponse
from app.core.schemas import AUTHENTICATED_RESPONSES, CONFLICT_RESPONSE
from app.modules.routines import service
from app.modules.routines.schemas import (
    RoutineCreate,
    RoutineList,
    RoutineResponse,
    RoutineUpdate,
)

router = APIRouter(prefix="/v1/routines", tags=["routines"], responses=AUTHENTICATED_RESPONSES)
_NOT_FOUND: dict[int | str, dict[str, Any]] = {404: {"model": ErrorResponse}}


@router.get("")
async def list_routines(principal: CurrentPrincipal, database: CurrentDatabase) -> RoutineList:
    """The user's favourites and routines by name. None of them is an entry."""
    async with database.user_transaction(principal) as connection:
        return await service.routines(connection)


@router.post("", status_code=201, responses=CONFLICT_RESPONSE | _NOT_FOUND)
async def create_routine(
    request: RoutineCreate, principal: CurrentPrincipal, database: CurrentDatabase
) -> RoutineResponse:
    async with database.user_transaction(principal) as connection:
        return await service.create(connection, request)


@router.patch("/{routine_id}", responses=CONFLICT_RESPONSE | _NOT_FOUND)
async def update_routine(
    routine_id: UUID,
    request: RoutineUpdate,
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> RoutineResponse:
    async with database.user_transaction(principal) as connection:
        return await service.update(connection, routine_id, request)


@router.delete("/{routine_id}", status_code=204, responses=CONFLICT_RESPONSE | _NOT_FOUND)
async def delete_routine(
    routine_id: UUID,
    operation_id: UUID,
    expected_revision: Annotated[int, Query(ge=1)],
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> None:
    """Delete the routine. Entries logged from it stay."""
    async with database.user_transaction(principal) as connection:
        await service.delete(connection, routine_id, operation_id, expected_revision)
