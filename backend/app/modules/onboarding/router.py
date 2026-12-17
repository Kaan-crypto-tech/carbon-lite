from typing import Any

from fastapi import APIRouter

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.errors import ErrorResponse
from app.core.schemas import AUTHENTICATED_RESPONSES, CONFLICT_RESPONSE
from app.modules.onboarding import service
from app.modules.onboarding.schemas import ResponseSubmission, SurveyDefinition, SurveyResponse

router = APIRouter(prefix="/v1/onboarding", tags=["onboarding"], responses=AUTHENTICATED_RESPONSES)
_NOT_FOUND: dict[int | str, dict[str, Any]] = {404: {"model": ErrorResponse}}


@router.get("/definition", responses=_NOT_FOUND)
async def get_definition(
    principal: CurrentPrincipal, database: CurrentDatabase
) -> SurveyDefinition:
    """The current published survey with its questions in Turkish and English."""
    async with database.user_transaction(principal) as connection:
        return await service.current_definition(connection)


@router.post("/responses", status_code=201, responses=CONFLICT_RESPONSE | _NOT_FOUND)
async def submit_response(
    request: ResponseSubmission, principal: CurrentPrincipal, database: CurrentDatabase
) -> SurveyResponse:
    """Submit answers to every asked question; "unknown" is a valid answer.

    The submission becomes the current answers. Earlier ones are kept.
    """
    async with database.user_transaction(principal) as connection:
        return await service.submit(connection, request)


@router.get("/responses/current", responses=_NOT_FOUND)
async def get_current_response(
    principal: CurrentPrincipal, database: CurrentDatabase
) -> SurveyResponse:
    """The latest submitted answers. 404 until the survey has been completed."""
    async with database.user_transaction(principal) as connection:
        return await service.current_response(connection)
