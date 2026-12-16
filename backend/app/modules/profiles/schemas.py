from datetime import datetime, time
from enum import StrEnum
from typing import Annotated
from zoneinfo import available_timezones

from pydantic import AfterValidator, BaseModel, Field, StringConstraints

from app.core.schemas import UpdateRequest, omittable


class Language(StrEnum):
    TURKISH = "tr"
    ENGLISH = "en"


class AgeBand(StrEnum):
    """Self-declared. Younger users have no valid choice (REQ-PRIV-001)."""

    FROM_13_TO_17 = "13_17"
    FROM_18 = "18_plus"


class Theme(StrEnum):
    SYSTEM = "system"
    LIGHT = "light"
    DARK = "dark"


def _known_timezone(value: str) -> str:
    if value not in available_timezones():
        raise ValueError("unknown time zone")
    return value


def _without_offset(value: time) -> time:
    if value.tzinfo is not None:
        raise ValueError("must be a local time")
    return value.replace(second=0, microsecond=0)


CountryCode = Annotated[str, StringConstraints(pattern=r"^[A-Z]{2}$")]
City = Annotated[str, StringConstraints(min_length=1, max_length=100)]
Timezone = Annotated[str, StringConstraints(max_length=64), AfterValidator(_known_timezone)]
LocalTime = Annotated[time, AfterValidator(_without_offset)]
Weekday = Annotated[int, Field(ge=1, le=7, description="ISO weekday, 1 = Monday")]


class ProfileResponse(BaseModel):
    """Fields are null and revision is 0 until the profile is saved."""

    language: Language | None
    country_code: str | None
    city: str | None
    timezone: str | None
    age_band: AgeBand | None
    revision: int
    updated_at: datetime | None


class ProfileUpdate(UpdateRequest):
    language: Language = omittable()
    country_code: CountryCode = omittable()
    city: City | None = None
    timezone: Timezone = omittable()
    age_band: AgeBand = omittable()


class PreferencesResponse(BaseModel):
    """Defaults are returned with revision 0 until preferences are saved."""

    theme: Theme
    reminder_enabled: bool
    reminder_weekday: int | None
    reminder_time: time | None
    revision: int
    updated_at: datetime | None


class PreferencesUpdate(UpdateRequest):
    theme: Theme = omittable()
    reminder_enabled: bool = omittable()
    reminder_weekday: Weekday | None = None
    reminder_time: LocalTime | None = None
