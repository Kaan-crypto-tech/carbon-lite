from datetime import date
from enum import StrEnum

from pydantic import BaseModel, Field

from app.modules.consumption.schemas import Category, UncomputableReason


class TotalStatus(StrEnum):
    """What a total covers. It never claims that the whole day was logged."""

    EMPTY = "empty"
    # Every logged entry has a result.
    CALCULATED = "calculated"
    # The sum leaves out entries without a result, so it is too low.
    PARTIAL = "partial"
    UNCOMPUTABLE = "uncomputable"


class CategoryTotal(BaseModel):
    category: Category
    status: TotalStatus
    kg_co2e: float | None = Field(description="Null: unknown, not zero.")
    entry_count: int
    uncomputable_count: int


class MissingResults(BaseModel):
    reason: UncomputableReason
    count: int


class SourceReference(BaseModel):
    source: str
    geography: str
    reference_year: int


class DayFootprint(BaseModel):
    """An estimate from the user's own entries for one day."""

    local_date: date
    status: TotalStatus
    kg_co2e: float | None = Field(
        description="Sum of the entries with a result. Null: unknown, not zero."
    )
    entry_count: int
    uncomputable_count: int
    approximate_count: int = Field(description="Entries whose amount is the user's estimate.")
    categories: list[CategoryTotal] = Field(
        description="Every category that can be logged. Others are not part of the total."
    )
    missing: list[MissingResults]
    sources: list[SourceReference] = Field(description="Sources of the factors that were used.")


class FootprintList(BaseModel):
    items: list[DayFootprint] = Field(description="One item per day, oldest first.")
