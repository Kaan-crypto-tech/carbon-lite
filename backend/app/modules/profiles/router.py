from fastapi import APIRouter

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.schemas import AUTHENTICATED_RESPONSES, CONFLICT_RESPONSE
from app.modules.profiles import service
from app.modules.profiles.schemas import (
    PreferencesResponse,
    PreferencesUpdate,
    ProfileResponse,
    ProfileUpdate,
)

router = APIRouter(prefix="/v1/me", tags=["profile"], responses=AUTHENTICATED_RESPONSES)


@router.get("")
async def get_profile(principal: CurrentPrincipal, database: CurrentDatabase) -> ProfileResponse:
    async with database.user_transaction(principal) as connection:
        return await service.get_profile(connection)


@router.patch("", responses=CONFLICT_RESPONSE)
async def update_profile(
    request: ProfileUpdate, principal: CurrentPrincipal, database: CurrentDatabase
) -> ProfileResponse:
    """Save the profile. The first save needs every field except the city."""
    async with database.user_transaction(principal) as connection:
        return await service.update_profile(connection, request)


@router.get("/preferences")
async def get_preferences(
    principal: CurrentPrincipal, database: CurrentDatabase
) -> PreferencesResponse:
    async with database.user_transaction(principal) as connection:
        return await service.get_preferences(connection)


@router.patch("/preferences", responses=CONFLICT_RESPONSE)
async def update_preferences(
    request: PreferencesUpdate, principal: CurrentPrincipal, database: CurrentDatabase
) -> PreferencesResponse:
    async with database.user_transaction(principal) as connection:
        return await service.update_preferences(connection, request)
