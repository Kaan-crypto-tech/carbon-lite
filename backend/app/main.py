"""Application factory."""

from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.routing import APIRoute

from app import __version__
from app.core import health
from app.core.auth import TokenVerifier
from app.core.config import Environment, Settings
from app.core.database import Database
from app.core.errors import register_error_handlers
from app.core.logging import configure_logging
from app.core.middleware import RequestContextMiddleware
from app.modules.consent.router import router as consent_router
from app.modules.consumption.router import router as consumption_router
from app.modules.deletion.router import router as deletion_router
from app.modules.footprint.router import router as footprint_router
from app.modules.onboarding.router import router as onboarding_router
from app.modules.profiles.router import router as profiles_router
from app.modules.routines.router import router as routines_router
from app.modules.science.router import router as science_router


def _operation_id(route: APIRoute) -> str:
    # Generated client method names depend on these. Rename functions with care.
    return route.name


def create_app(settings: Settings) -> FastAPI:
    database = Database(settings.database_url.get_secret_value())
    token_verifier = TokenVerifier(settings.auth_issuer)

    @asynccontextmanager
    async def lifespan(_: FastAPI) -> AsyncIterator[None]:
        await database.open()
        try:
            yield
        finally:
            await token_verifier.close()
            await database.close()

    is_production = settings.environment is Environment.PRODUCTION
    app = FastAPI(
        title="CarbonLite API",
        version=__version__,
        lifespan=lifespan,
        generate_unique_id_function=_operation_id,
        openapi_url=None if is_production else "/openapi.json",
        docs_url=None if is_production else "/docs",
        redoc_url=None,
    )
    app.state.database = database
    app.state.token_verifier = token_verifier
    app.add_middleware(RequestContextMiddleware)
    register_error_handlers(app)
    app.include_router(health.router)
    app.include_router(profiles_router)
    app.include_router(consent_router)
    app.include_router(deletion_router)
    app.include_router(onboarding_router)
    app.include_router(science_router)
    app.include_router(consumption_router)
    app.include_router(footprint_router)
    app.include_router(routines_router)
    return app


def run_app() -> FastAPI:
    """Entry point for Uvicorn: uvicorn --factory app.main:run_app."""
    configure_logging()
    return create_app(Settings())  # type: ignore[call-arg]
