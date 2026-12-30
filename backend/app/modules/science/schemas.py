from enum import StrEnum

from pydantic import BaseModel, Field


class LocalizedName(BaseModel):
    tr: str
    en: str


class FoodBasis(StrEnum):
    """The state in which the food is weighed."""

    RAW = "raw"
    COOKED = "cooked"
    AS_SOLD = "as_sold"


class Food(BaseModel):
    key: str
    name: LocalizedName
    basis: FoodBasis
    portion_mass_g: float | None = Field(
        description="Grams in one standard portion. Null: enter grams, no portion is sourced."
    )
    calculable: bool = Field(description="Whether an approved emission factor is in use.")


class FoodGroup(BaseModel):
    key: str
    name: LocalizedName
    foods: list[Food]


class FoodCatalog(BaseModel):
    groups: list[FoodGroup]


class TransportKind(StrEnum):
    """Which formula applies (METHODOLOGY.md, section 5)."""

    CAR = "car"
    VEHICLE = "vehicle"
    PASSENGER = "passenger"
    ACTIVE = "active"
    FLIGHT = "flight"


class ConsumptionUnit(StrEnum):
    LITRES_PER_100_KM = "L_per_100km"
    KWH_PER_100_KM = "kWh_per_100km"


class CarFuel(BaseModel):
    key: str
    name: LocalizedName
    consumption_unit: ConsumptionUnit
    calculable: bool


class TransportMode(BaseModel):
    key: str
    name: LocalizedName
    kind: TransportKind
    max_occupants: int | None = Field(
        description="Cars and motorcycles: how many people the trip can be shared by."
    )
    fuels: list[CarFuel] | None = Field(description="Cars only.")
    calculable: bool = Field(
        description="Whether a result is possible now. A car needs a calculable fuel, a flight a"
        " calculable cabin class."
    )
    comparable: bool = Field(description="Can be named as what a walk or a bicycle trip replaced.")


class CabinClass(BaseModel):
    key: str
    name: LocalizedName
    domestic: bool = Field(description="Offered on flights within one country.")
    calculable: bool


class Airport(BaseModel):
    iata: str
    name: str
    city: str | None
    region: str | None
    country_code: str


class AirportList(BaseModel):
    items: list[Airport]


class TransportCatalog(BaseModel):
    modes: list[TransportMode]
    cabins: list[CabinClass]
