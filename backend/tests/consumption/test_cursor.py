import base64
import json
from datetime import UTC, date, datetime
from uuid import UUID

import pytest

from app.core.errors import AppError
from app.modules.consumption.cursor import decode_cursor, encode_cursor

POSITION = (date(2026, 12, 21), datetime(2026, 12, 21, 9, 30, 0, 123456, UTC), UUID(int=7))


def raw(content: object) -> str:
    return base64.urlsafe_b64encode(json.dumps(content).encode()).decode()


@pytest.mark.parametrize("category", [None, "food"])
def test_a_position_survives_the_round_trip(category: str | None) -> None:
    assert decode_cursor(encode_cursor(category, POSITION), category) == POSITION


@pytest.mark.parametrize(
    "cursor",
    [
        "",
        "not base64!",
        "ü",
        base64.urlsafe_b64encode(b"\xff\xfe").decode(),
        raw({}),
        raw([None, "2026-12-21"]),
        raw([None, 1, 2, 3]),
        raw([None, "2026-13-01", "2026-12-21T00:00:00+00:00", str(UUID(int=7))]),
        # Without an offset the position in time would be ambiguous.
        raw([None, "2026-12-21", "2026-12-21T00:00:00", str(UUID(int=7))]),
        raw([None, "2026-12-21", "2026-12-21T00:00:00+00:00", "x' OR 1=1"]),
        encode_cursor("food", POSITION),
    ],
)
def test_other_cursors_are_refused(cursor: str) -> None:
    with pytest.raises(AppError) as error:
        decode_cursor(cursor, None)
    assert error.value.status == 400
