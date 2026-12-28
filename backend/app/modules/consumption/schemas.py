from datetime import date, datetime
from decimal import Decimal
from enum import StrEnum
from typing import Annotated, Literal
from uuid import UUID

from pydantic import AfterValidator, BaseModel, Field, StringConstraints

from app.core.schemas import RequestModel
from app.modules.profiles.schemas import Timezone


class Meal(StrEnum):
    BREAKFAST = "breakfast"
    LUNCH = "lunch"
    DINNER = "dinner"
    SNACK = "snack"
    WHOLE_DAY = "whole_day"


class FoodUnit(StrEnum):
    GRAM = "g"
    PORTION = "portion"


class EntryProvenance(StrEnum):
    """How sure the user is of the amount. The app never claims a measurement."""

    USER_REPORTED = "user_reported"
    APPROXIMATE = "approximate"


# The upper bounds only stop typing errors. They are not recommendations.
MAXIMUM_AMOUNT = {FoodUnit.GRAM: 10_000, FoodUnit.PORTION: 50}


def _two_decimals(value: float) -> float:
    if Decimal(str(value)).as_tuple().exponent < -2:  # type: ignore[operator]
        raise ValueError("at most two decimals")
    return value


Amount = Annotated[
    float,
    Field(gt=0, le=10_000, allow_inf_nan=False, description="At most two decimals."),
    AfterValidator(_two_decimals),
]
FoodKey = Annotated[str, StringConstraints(pattern=r"^[a-z][a-z0-9_]{0,63}$")]


class FoodEntry(RequestModel):
    food_key: FoodKey
    meal: Meal
    amount: Amount
    unit: FoodUnit


class ActivityFields(RequestModel):
    operation_id: UUID = Field(
        description="New for every change. Repeat it unchanged when retrying the same request."
    )
    local_date: date
    timezone: Timezone
    provenance: EntryProvenance
    food: FoodEntry


class ActivityCreate(ActivityFields):
    id: UUID = Field(description="Chosen by the client, so a retry cannot create a duplicate.")
    category: Literal["food"]


class ActivityUpdate(ActivityFields):
    """Replaces every editable field."""

    expected_revision: int = Field(ge=1)


class FoodEntryResponse(BaseModel):
    food_key: str
    meal: Meal
    amount: float
    unit: FoodUnit
    mass_g: float


class ResultStatus(StrEnum):
    CALCULATED = "calculated"
    UNCOMPUTABLE = "uncomputable"


class UncomputableReason(StrEnum):
    MISSING_FACTOR = "missing_factor"
    UNSPECIFIED_FOOD = "unspecified_food"
    UNAPPROVED_PORTION = "unapproved_portion"


class FactorReference(BaseModel):
    """Where the emission factor of a result comes from."""

    key: str
    version: int
    source: str
    geography: str
    reference_year: int
    limitations: str


class EstimatedResult(BaseModel):
    """An estimate, never a measurement. Null emissions are unknown, not zero."""

    status: ResultStatus
    kg_co2e: float | None
    reason: UncomputableReason | None
    factor: FactorReference | None
    method_version: int
    calculated_at: datetime


class ActivityResponse(BaseModel):
    id: UUID
    category: Literal["food"]
    local_date: date
    timezone: str
    provenance: EntryProvenance
    food: FoodEntryResponse
    result: EstimatedResult
    revision: int
    updated_at: datetime


class ActivityList(BaseModel):
    items: list[ActivityResponse]
