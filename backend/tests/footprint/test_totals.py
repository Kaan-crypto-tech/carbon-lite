"""Daily totals added up by hand (REQ-CALC-002, 010)."""

from datetime import date
from decimal import Decimal
from typing import Any
from uuid import uuid4

from app.modules.footprint.service import day_footprint

DAY = date(2026, 12, 29)


def row(kg: str | None, category: str = "food", **changes: Any) -> dict[str, Any]:  # noqa: ANN401
    return {
        "id": uuid4(),
        "category": category,
        "provenance": "user_reported",
        "kg_co2e": None if kg is None else Decimal(kg),
        "uncomputable": "missing_factor" if kg is None else None,
        "source": None if kg is None else "Synthetic",
        "geography": None if kg is None else "nowhere",
        "reference_year": None if kg is None else 2000,
    } | changes


def test_adds_exactly_and_splits_by_category() -> None:
    # 0.1 + 0.2 + 1.5 = 1.8, of which food is 0.3.
    result = day_footprint(DAY, [row("0.1"), row("0.2"), row("1.5", "transport")])
    assert result.status == "calculated"
    assert result.kg_co2e == 1.8
    assert [(c.category, c.kg_co2e) for c in result.categories] == [
        ("food", 0.3),
        ("transport", 1.5),
    ]
    assert result.missing == []
    assert len(result.sources) == 1


def test_an_empty_day_is_unknown_not_zero() -> None:
    result = day_footprint(DAY, [])
    assert (result.status, result.kg_co2e, result.entry_count) == ("empty", None, 0)
    assert {c.status for c in result.categories} == {"empty"}
    assert all(c.kg_co2e is None for c in result.categories)


def test_a_missing_result_makes_the_total_partial() -> None:
    metro = row(None, "transport", uncomputable="unsupported_mode")
    result = day_footprint(DAY, [row("2"), row(None), row(None), metro])
    assert (result.status, result.kg_co2e, result.uncomputable_count) == ("partial", 2, 3)
    food, transport = result.categories
    assert (food.status, food.kg_co2e, food.uncomputable_count) == ("partial", 2, 2)
    assert (transport.status, transport.kg_co2e) == ("uncomputable", None)
    assert [(m.reason, m.count) for m in result.missing] == [
        ("missing_factor", 2),
        ("unsupported_mode", 1),
    ]


def test_without_any_result_there_is_no_number() -> None:
    result = day_footprint(DAY, [row(None)])
    assert (result.status, result.kg_co2e) == ("uncomputable", None)
    assert result.sources == []


def test_a_zero_by_method_is_a_known_result() -> None:
    walk = row("0", "transport", source=None, geography=None, reference_year=None)
    result = day_footprint(DAY, [walk])
    assert (result.status, result.kg_co2e) == ("calculated", 0)


def test_one_entry_counts_once_and_estimates_are_counted() -> None:
    meal = row("1", provenance="approximate")
    result = day_footprint(DAY, [meal, meal, row("1")])
    assert (result.kg_co2e, result.entry_count, result.approximate_count) == (2, 2, 1)
