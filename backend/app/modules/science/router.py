from typing import Annotated

from fastapi import APIRouter, Query

from app.core.auth import CurrentPrincipal
from app.core.database import CurrentDatabase
from app.core.schemas import AUTHENTICATED_RESPONSES
from app.modules.science import airports, service, transport
from app.modules.science.schemas import AirportList, FoodCatalog, TransportCatalog

router = APIRouter(prefix="/v1/catalogs", tags=["catalogs"], responses=AUTHENTICATED_RESPONSES)


@router.get("/food")
async def get_food_catalog(
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> FoodCatalog:
    """Foods that can be logged, by group."""
    async with database.user_transaction(principal) as connection:
        return await service.food_catalog(connection)


@router.get("/airports")
async def search_airports(
    query: Annotated[str, Query(min_length=2, max_length=60)],
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> AirportList:
    """Up to 20 airports by code, name, city or region. Accents do not matter."""
    async with database.user_transaction(principal) as connection:
        return await airports.search(connection, query)


@router.get("/transport")
async def get_transport_catalog(
    principal: CurrentPrincipal,
    database: CurrentDatabase,
) -> TransportCatalog:
    """Transport modes and car fuels that can be logged."""
    async with database.user_transaction(principal) as connection:
        active = await service.active_factors(connection)
        return await transport.catalog(connection, active)
