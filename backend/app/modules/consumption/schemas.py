from datetime import date, datetime
from decimal import Decimal
from enum import StrEnum
from typing import Annotated, Self
from uuid import UUID

from pydantic import AfterValidator, BaseModel, Field, StringConstraints, model_validator

from app.core.schemas import RequestModel
from app.modules.profiles.schemas import Timezone
from app.modules.science.schemas import Airport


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
Key = Annotated[str, StringConstraints(pattern=r"^[a-z][a-z0-9_]{0,63}$")]
FoodKey = Key
Distance = Annotated[
    float,
    Field(gt=0, le=5_000, allow_inf_nan=False, description="Kilometres, at most two decimals."),
    AfterValidator(_two_decimals),
]


class FoodEntry(RequestModel):
    food_key: FoodKey
    meal: Meal
    amount: Amount
    unit: FoodUnit


class Category(StrEnum):
    FOOD = "food"
    TRANSPORT = "transport"


IataCode = Annotated[str, StringConstraints(pattern=r"^[A-Z]{3}$")]
FuelUse = Annotated[float, Field(gt=0, le=60, allow_inf_nan=False)]


class FlightEntry(RequestModel):
    """One take-off and landing. A connection is a second entry."""

    origin: IataCode
    destination: IataCode
    cabin: Key


class Alternative(RequestModel):
    """How the user would have travelled instead. A car is counted with one person."""

    mode: Key
    fuel: Key | None = Field(default=None, description="Cars only.")
    consumption: FuelUse | None = Field(
        default=None, description="Cars only, per 100 km in the fuel's unit. Null: not known."
    )


class TransportEntry(RequestModel):
    mode: Key
    distance_km: Distance | None = Field(
        default=None, description="Required, except for a flight, whose distance is calculated."
    )
    fuel: Key | None = Field(default=None, description="Cars only.")
    consumption: float | None = Field(
        default=None,
        gt=0,
        le=60,
        allow_inf_nan=False,
        description="Cars only, per 100 km in the fuel's unit. Null: not known.",
    )
    occupants: int | None = Field(
        default=None, ge=1, le=9, description="People in the car or on the motorcycle."
    )
    flight: FlightEntry | None = Field(default=None, description="Flights only.")
    instead_of: Alternative | None = Field(
        default=None, description="Walking and cycling only, for the comparison."
    )


class EntryFields(RequestModel):
    """What is logged, without a day: also the content of a routine."""

    provenance: EntryProvenance
    food: FoodEntry | None = None
    transport: TransportEntry | None = None

    @model_validator(mode="after")
    def _one_entry(self) -> Self:
        if (self.food is None) == (self.transport is None):
            raise ValueError("give exactly one of food or transport")
        return self

    @property
    def entry_category(self) -> Category:
        return Category.FOOD if self.food is not None else Category.TRANSPORT


class ActivityFields(EntryFields):
    operation_id: UUID = Field(
        description="New for every change. Repeat it unchanged when retrying the same request."
    )
    local_date: date
    timezone: Timezone


class ActivityCreate(ActivityFields):
    id: UUID = Field(description="Chosen by the client, so a retry cannot create a duplicate.")
    category: Category = Field(description="Names the entry that is given.")
    routine_id: UUID | None = Field(
        default=None, description="The routine whose suggestion for this day is answered."
    )

    @model_validator(mode="after")
    def _category_matches(self) -> Self:
        if self.category != self.entry_category:
            raise ValueError("the category does not match the entry")
        return self


class ActivityUpdate(ActivityFields):
    """Replaces every editable field."""

    expected_revision: int = Field(ge=1)


class FoodEntryResponse(BaseModel):
    food_key: str
    meal: Meal
    amount: float
    unit: FoodUnit
    mass_g: float


class FlightResponse(BaseModel):
    origin: Airport
    destination: Airport
    cabin: str


class AlternativeResponse(BaseModel):
    mode: str
    fuel: str | None
    consumption: float | None


class TransportEntryResponse(BaseModel):
    mode: str
    distance_km: float
    fuel: str | None
    consumption: float | None
    occupants: int | None
    flight: FlightResponse | None
    instead_of: AlternativeResponse | None


class ResultStatus(StrEnum):
    CALCULATED = "calculated"
    UNCOMPUTABLE = "uncomputable"


class UncomputableReason(StrEnum):
    MISSING_FACTOR = "missing_factor"
    UNSPECIFIED_FOOD = "unspecified_food"
    UNAPPROVED_PORTION = "unapproved_portion"
    UNSUPPORTED_MODE = "unsupported_mode"
    MISSING_FUEL_CONSUMPTION = "missing_fuel_consumption"
    MISSING_CHARGING_EFFICIENCY = "missing_charging_efficiency"


class CalculationMethod(StrEnum):
    EMISSION_FACTOR = "emission_factor"
    # Walking and cycling burn no fuel within the boundary (MET-011). This does
    # not claim that their whole life cycle is free of emissions.
    NO_OPERATIONAL_EMISSIONS = "no_operational_emissions"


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
    method: CalculationMethod
    kg_co2e: float | None
    reason: UncomputableReason | None
    factor: FactorReference | None
    method_version: int
    calculated_at: datetime


class Comparison(BaseModel):
    """What the same distance would have caused with `instead_of`.

    A hypothetical estimate. It is not part of any footprint and is never
    subtracted from one (REQ-CALC-008).
    """

    status: ResultStatus
    kg_co2e: float | None
    reason: UncomputableReason | None
    factor: FactorReference | None


class ActivityResponse(BaseModel):
    id: UUID
    category: Category
    local_date: date
    timezone: str
    provenance: EntryProvenance
    food: FoodEntryResponse | None
    transport: TransportEntryResponse | None
    result: EstimatedResult
    comparison: Comparison | None
    routine_id: UUID | None
    revision: int
    updated_at: datetime


class ActivityList(BaseModel):
    items: list[ActivityResponse]


class ActivityPage(BaseModel):
    items: list[ActivityResponse]
    next_cursor: str | None = Field(
        description="Pass it back with the same filter for the next page. Null: the end."
    )
