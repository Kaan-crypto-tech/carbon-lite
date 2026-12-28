"""Rules for the dates of logged activities."""

from datetime import date, datetime, timedelta
from enum import StrEnum
from zoneinfo import ZoneInfo

# Entries can be added and changed for today and the seven days before it
# (REQ-ACCOUNT-003). Deleting has no time limit.
EDIT_WINDOW_DAYS = 7


class DateProblem(StrEnum):
    FUTURE = "future_date"
    WINDOW_CLOSED = "window_closed"


def date_problem(local_date: date, timezone: str, now: datetime) -> DateProblem | None:
    """Judge a date by the calendar of the entry's own time zone."""
    today = now.astimezone(ZoneInfo(timezone)).date()
    if local_date > today:
        return DateProblem.FUTURE
    if local_date < today - timedelta(days=EDIT_WINDOW_DAYS):
        return DateProblem.WINDOW_CLOSED
    return None
