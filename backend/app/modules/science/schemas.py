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
