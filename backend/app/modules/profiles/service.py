from http import HTTPStatus
from typing import Any

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.profiles import repository
from app.modules.profiles.repository import Table
from app.modules.profiles.schemas import (
    PreferencesResponse,
    PreferencesUpdate,
    ProfileResponse,
    ProfileUpdate,
    Theme,
)

_REQUIRED_PROFILE_FIELDS = ("language", "country_code", "timezone", "age_band")

_EMPTY_PROFILE = ProfileResponse(
    language=None,
    country_code=None,
    city=None,
    timezone=None,
    age_band=None,
    revision=0,
    updated_at=None,
)
# Matches the column defaults. Weekly reminders are on by default (REQ-CORE-002).
_DEFAULT_PREFERENCES = PreferencesResponse(
    theme=Theme.SYSTEM,
    reminder_enabled=True,
    reminder_weekday=None,
    reminder_time=None,
    revision=0,
    updated_at=None,
)


async def get_profile(connection: Connection) -> ProfileResponse:
    row = await repository.find(connection, "profiles")
    return ProfileResponse(**row) if row else _EMPTY_PROFILE


async def update_profile(connection: Connection, request: ProfileUpdate) -> ProfileResponse:
    changes = request.changes()
    if request.expected_revision == 0:
        missing = [name for name in _REQUIRED_PROFILE_FIELDS if name not in changes]
        if missing:
            raise AppError(
                HTTPStatus.UNPROCESSABLE_ENTITY,
                "VALIDATION_ERROR",
                "Some fields are invalid.",
                details={
                    "fields": [{"path": ["body", name], "code": "missing"} for name in missing]
                },
            )
    return ProfileResponse(
        **await _save(connection, "profiles", changes, request.expected_revision)
    )


async def get_preferences(connection: Connection) -> PreferencesResponse:
    row = await repository.find(connection, "preferences")
    return PreferencesResponse(**row) if row else _DEFAULT_PREFERENCES


async def update_preferences(
    connection: Connection, request: PreferencesUpdate
) -> PreferencesResponse:
    return PreferencesResponse(
        **await _save(connection, "preferences", request.changes(), request.expected_revision)
    )


async def _save(
    connection: Connection, table: Table, changes: dict[str, Any], expected_revision: int
) -> dict[str, Any]:
    if expected_revision == 0:
        row = await repository.insert(connection, table, changes)
    else:
        row = await repository.update(connection, table, changes, expected_revision)
    if row is None:
        current = await repository.find(connection, table)
        raise AppError(
            HTTPStatus.CONFLICT,
            "REVISION_CONFLICT",
            "The record has changed.",
            details={"current_revision": current["revision"] if current else 0},
        )
    return row
