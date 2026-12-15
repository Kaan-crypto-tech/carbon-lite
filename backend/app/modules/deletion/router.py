"""Account deletion. The rules live in private.delete_current_account()."""

from datetime import datetime
from typing import Literal
from uuid import UUID

from fastapi import APIRouter
from pydantic import BaseModel

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.schemas import AUTHENTICATED_RESPONSES, RequestModel

router = APIRouter(
    prefix="/v1/deletion-requests", tags=["deletion"], responses=AUTHENTICATED_RESPONSES
)


class DeletionRequest(RequestModel):
    kind: Literal["account"]


class DeletionResponse(BaseModel):
    """A receipt that contains no reference to the deleted account."""

    id: UUID
    kind: Literal["account"]
    status: Literal["completed"]
    completed_at: datetime


@router.post("")
async def request_deletion(
    _: DeletionRequest, principal: CurrentPrincipal, database: CurrentDatabase
) -> DeletionResponse:
    """Delete the signed-in account and its data at once. This cannot be undone."""
    async with database.user_transaction(principal) as connection:
        cursor = await connection.execute(
            "SELECT id, kind, status, completed_at FROM private.delete_current_account()"
        )
        row = await cursor.fetchone()
    if row is None:
        raise RuntimeError("account deletion returned no receipt")
    return DeletionResponse(**row)
