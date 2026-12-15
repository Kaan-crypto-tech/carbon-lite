"""Liveness and readiness endpoints. They reveal no operational detail."""

from http import HTTPStatus
from typing import Literal

from fastapi import APIRouter, Request
from pydantic import BaseModel

from app.core.database import Database
from app.core.errors import AppError, ErrorResponse

router = APIRouter(tags=["health"])


class StatusResponse(BaseModel):
    status: Literal["ok"]


@router.get("/health")
async def get_health() -> StatusResponse:
    """Report that the process is running, without checking dependencies."""
    return StatusResponse(status="ok")


@router.get("/ready", responses={503: {"model": ErrorResponse}})
async def get_readiness(request: Request) -> StatusResponse:
    """Report whether the API can reach its database."""
    database: Database = request.app.state.database
    if not await database.is_ready():
        raise AppError(
            HTTPStatus.SERVICE_UNAVAILABLE,
            "SERVICE_UNAVAILABLE",
            "The service is temporarily unavailable.",
        )
    return StatusResponse(status="ok")
