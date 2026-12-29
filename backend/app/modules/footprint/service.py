"""Daily totals, added up from the current results on every read.

Nothing is stored, so a total can never be older than the entries behind it
(REQ-CALC-006).
"""

from collections import Counter
from collections.abc import Iterable
from datetime import date, timedelta
from decimal import Decimal
from typing import Any

from app.core.database import Connection
from app.modules.consumption.schemas import Category, EntryProvenance
from app.modules.consumption.service import rows_in_period
from app.modules.footprint.schemas import (
    CategoryTotal,
    DayFootprint,
    FootprintList,
    MissingResults,
    SourceReference,
    TotalStatus,
)


def _total(rows: list[dict[str, Any]]) -> tuple[TotalStatus, Decimal | None, int]:
    """Status, sum of the known results and number of unknown ones (REQ-CALC-010)."""
    known = [row["kg_co2e"] for row in rows if row["kg_co2e"] is not None]
    unknown = len(rows) - len(known)
    if not rows:
        return TotalStatus.EMPTY, None, 0
    if not known:
        return TotalStatus.UNCOMPUTABLE, None, unknown
    status = TotalStatus.PARTIAL if unknown else TotalStatus.CALCULATED
    return status, sum(known, Decimal(0)), unknown


def _category(category: Category, rows: list[dict[str, Any]]) -> CategoryTotal:
    status, kg_co2e, unknown = _total(rows)
    return CategoryTotal(
        category=category,
        status=status,
        kg_co2e=kg_co2e,
        entry_count=len(rows),
        uncomputable_count=unknown,
    )


def day_footprint(local_date: date, rows: Iterable[dict[str, Any]]) -> DayFootprint:
    # Each entry is one component. The key makes sure that it counts once (REQ-CALC-002).
    entries = list({row["id"]: row for row in rows}.values())
    status, kg_co2e, unknown = _total(entries)
    reasons = Counter(row["uncomputable"] for row in entries if row["uncomputable"] is not None)
    sources = {
        (row["source"], row["geography"], row["reference_year"])
        for row in entries
        if row["source"] is not None
    }
    return DayFootprint(
        local_date=local_date,
        status=status,
        kg_co2e=kg_co2e,
        entry_count=len(entries),
        uncomputable_count=unknown,
        approximate_count=sum(row["provenance"] == EntryProvenance.APPROXIMATE for row in entries),
        categories=[
            _category(category, [row for row in entries if row["category"] == category])
            for category in Category
        ],
        missing=[
            MissingResults(reason=reason, count=count)
            for reason, count in sorted(reasons.items(), key=lambda item: (-item[1], item[0]))
        ],
        sources=[
            SourceReference(source=source, geography=geography, reference_year=year)
            for source, geography, year in sorted(sources)
        ],
    )


async def in_period(connection: Connection, start: date, end: date) -> FootprintList:
    rows = await rows_in_period(connection, start, end)
    days = [start + timedelta(days=offset) for offset in range((end - start).days)]
    return FootprintList(
        items=[
            day_footprint(day, (row for row in rows if row["local_date"] == day)) for day in days
        ]
    )
