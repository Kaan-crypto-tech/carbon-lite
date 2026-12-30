"""Dates and amounts of logged activities, without a database."""

from datetime import UTC, date, datetime, timedelta
from typing import Any
from uuid import uuid4

import pytest
from pydantic import ValidationError

from app.modules.consumption.rules import DateProblem, date_problem
from app.modules.consumption.schemas import ActivityCreate

# 01:30 on 22 December in Istanbul, still 21 December in New York.
NOW = datetime(2026, 12, 21, 22, 30, tzinfo=UTC)


@pytest.mark.parametrize(
    ("day", "timezone", "expected"),
    [
        (date(2026, 12, 22), "Europe/Istanbul", None),
        (date(2026, 12, 23), "Europe/Istanbul", DateProblem.FUTURE),
        (date(2026, 12, 22), "America/New_York", DateProblem.FUTURE),
        (date(2026, 12, 15), "Europe/Istanbul", None),
        (date(2026, 12, 14), "Europe/Istanbul", DateProblem.WINDOW_CLOSED),
        (date(2026, 12, 14), "America/New_York", None),
        (date(2026, 12, 13), "America/New_York", DateProblem.WINDOW_CLOSED),
    ],
)
def test_the_window_follows_the_local_calendar(
    day: date, timezone: str, expected: DateProblem | None
) -> None:
    assert date_problem(day, timezone, NOW) is expected


@pytest.mark.parametrize(
    ("now", "timezone", "today"),
    [
        # One second before and at midnight in Istanbul.
        ("2026-12-21T20:59:59+00:00", "Europe/Istanbul", date(2026, 12, 21)),
        ("2026-12-21T21:00:00+00:00", "Europe/Istanbul", date(2026, 12, 22)),
        # Berlin: 23 hours on 29 March 2026, 25 hours on 25 October 2026.
        ("2026-03-29T21:59:59+00:00", "Europe/Berlin", date(2026, 3, 29)),
        ("2026-03-29T22:00:00+00:00", "Europe/Berlin", date(2026, 3, 30)),
        ("2026-10-25T22:59:59+00:00", "Europe/Berlin", date(2026, 10, 25)),
        ("2026-10-25T23:00:00+00:00", "Europe/Berlin", date(2026, 10, 26)),
        # The same moment is two different days at the ends of the calendar.
        ("2026-12-31T11:00:00+00:00", "Pacific/Kiritimati", date(2027, 1, 1)),
        ("2026-12-31T11:00:00+00:00", "Pacific/Pago_Pago", date(2026, 12, 31)),
    ],
)
def test_the_window_has_whole_calendar_days(now: str, timezone: str, today: date) -> None:
    moment = datetime.fromisoformat(now)

    def problem(days: int) -> DateProblem | None:
        return date_problem(today + timedelta(days=days), timezone, moment)

    assert [problem(days) for days in (1, 0, -7, -8)] == [
        DateProblem.FUTURE,
        None,
        None,
        DateProblem.WINDOW_CLOSED,
    ]


def request(**food: Any) -> dict[str, Any]:  # noqa: ANN401 - may be invalid on purpose
    return {
        "id": str(uuid4()),
        "operation_id": str(uuid4()),
        "category": "food",
        "local_date": "2026-12-21",
        "timezone": "Europe/Istanbul",
        "provenance": "user_reported",
        "food": {"food_key": "apple", "meal": "snack", "amount": 120.25, "unit": "g"} | food,
    }


def test_accepts_a_complete_entry() -> None:
    assert ActivityCreate.model_validate(request()).food.amount == 120.25


@pytest.mark.parametrize(
    "food",
    [
        {"amount": 0},
        {"amount": -1},
        {"amount": float("nan")},
        {"amount": float("inf")},
        {"amount": 10_001},
        {"amount": 1.234},
        {"amount": None},
        {"unit": "ml"},
        {"meal": "brunch"},
        {"kg_co2e": 1},
    ],
)
def test_refuses_invalid_entries(food: dict[str, Any]) -> None:
    with pytest.raises(ValidationError):
        ActivityCreate.model_validate(request(**food))


def test_a_client_cannot_claim_a_measurement() -> None:
    with pytest.raises(ValidationError):
        ActivityCreate.model_validate(request() | {"provenance": "measured"})


def trip(**transport: Any) -> dict[str, Any]:  # noqa: ANN401 - may be invalid on purpose
    body = request()
    del body["food"]
    return body | {
        "category": "transport",
        "transport": {"mode": "bus", "distance_km": 12.5} | transport,
    }


def test_accepts_a_trip() -> None:
    assert ActivityCreate.model_validate(trip()).transport is not None


@pytest.mark.parametrize(
    "change",
    [
        {"transport": {"mode": "bus", "distance_km": 0}},
        {"transport": {"mode": "bus", "distance_km": 5001}},
        {"transport": {"mode": "bus", "distance_km": 1.001}},
        {"transport": {"mode": "car", "distance_km": 1, "occupants": 0}},
        {"transport": {"mode": "car", "distance_km": 1, "consumption": -1}},
        {"category": "food"},
        {"food": {"food_key": "apple", "meal": "snack", "amount": 1, "unit": "g"}},
    ],
)
def test_refuses_invalid_trips(change: dict[str, Any]) -> None:
    with pytest.raises(ValidationError):
        ActivityCreate.model_validate(trip() | change)
