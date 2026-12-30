from datetime import datetime
from typing import Annotated
from uuid import UUID

from pydantic import AfterValidator, BaseModel, Field, StringConstraints

from app.modules.consumption.schemas import (
    AlternativeResponse,
    Category,
    EntryFields,
    EntryProvenance,
    FlightResponse,
    FoodEntry,
)

MAXIMUM_ROUTINES = 50


def _weekdays(value: list[int]) -> list[int]:
    return sorted(set(value))


Name = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=60)]
Weekdays = Annotated[
    list[Annotated[int, Field(ge=1, le=7)]],
    Field(
        max_length=7,
        description="ISO weekdays to suggest it on, 1 = Monday. Empty: only a favourite.",
    ),
    AfterValidator(_weekdays),
]


class RoutineFields(EntryFields):
    operation_id: UUID = Field(
        description="New for every change. Repeat it unchanged when retrying the same request."
    )
    name: Name
    weekdays: Weekdays


class RoutineCreate(RoutineFields):
    id: UUID = Field(description="Chosen by the client, so a retry cannot create a duplicate.")


class RoutineUpdate(RoutineFields):
    """Replaces every field. Entries that were already logged stay as they are."""

    expected_revision: int = Field(ge=1)


class RoutineTransport(BaseModel):
    """A trip to log, with the airports' names for display."""

    mode: str
    distance_km: float | None
    fuel: str | None
    consumption: float | None
    occupants: int | None
    flight: FlightResponse | None
    instead_of: AlternativeResponse | None


class RoutineResponse(BaseModel):
    id: UUID
    name: str
    category: Category
    provenance: EntryProvenance
    food: FoodEntry | None
    transport: RoutineTransport | None
    weekdays: list[int]
    revision: int
    created_at: datetime
    updated_at: datetime


class RoutineList(BaseModel):
    items: list[RoutineResponse]
