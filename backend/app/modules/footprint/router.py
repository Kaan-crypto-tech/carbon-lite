from datetime import date
from typing import Annotated

from fastapi import APIRouter, Query

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.schemas import AUTHENTICATED_RESPONSES
from app.modules.footprint import service
from app.modules.footprint.schemas import FootprintList

router = APIRouter(prefix="/v1/footprints", tags=["footprints"], responses=AUTHENTICATED_RESPONSES)


@router.get("")
async def list_footprints(
    start_date: date,
    end_date: Annotated[date, Query(description="Exclusive. At most 31 days after the start.")],
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> FootprintList:
    """Estimated totals per day, by category, with what is missing from them."""
    async with database.user_transaction(principal) as connection:
        return await service.in_period(connection, start_date, end_date)
