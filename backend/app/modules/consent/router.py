from fastapi import APIRouter

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.schemas import AUTHENTICATED_RESPONSES, CONFLICT_RESPONSE
from app.modules.consent import service
from app.modules.consent.schemas import (
    ConsentGrant,
    ConsentListResponse,
    ConsentPurpose,
    ConsentResponse,
)
from app.modules.profiles.schemas import Language

router = APIRouter(prefix="/v1/consents", tags=["consent"], responses=AUTHENTICATED_RESPONSES)


@router.get("")
async def list_consents(
    principal: CurrentPrincipal, database: CurrentDatabase, locale: Language = Language.TURKISH
) -> ConsentListResponse:
    """List every purpose. The locale selects the language of the consent texts."""
    async with database.user_transaction(principal) as connection:
        return ConsentListResponse(items=await service.list_consents(connection, locale))


@router.post("/{purpose}/grant", responses=CONFLICT_RESPONSE)
async def grant_consent(
    purpose: ConsentPurpose,
    request: ConsentGrant,
    principal: CurrentPrincipal,
    database: CurrentDatabase,
    locale: Language = Language.TURKISH,
) -> ConsentResponse:
    async with database.user_transaction(principal) as connection:
        return await service.grant(connection, purpose, request.document_id, locale)


@router.post("/{purpose}/withdraw")
async def withdraw_consent(
    purpose: ConsentPurpose,
    principal: CurrentPrincipal,
    database: CurrentDatabase,
    locale: Language = Language.TURKISH,
) -> ConsentResponse:
    async with database.user_transaction(principal) as connection:
        return await service.withdraw(connection, purpose, locale)
