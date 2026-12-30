"""Opaque positions in the history. They carry no authorization: row level
security decides whose entries a page contains."""

import base64
import json
from datetime import date, datetime
from http import HTTPStatus
from uuid import UUID

from app.core.errors import AppError
from app.modules.consumption.repository import Position


def encode_cursor(category: str | None, position: Position) -> str:
    day, created, activity_id = position
    content = json.dumps([category, day.isoformat(), created.isoformat(), str(activity_id)])
    return base64.urlsafe_b64encode(content.encode()).decode()


def decode_cursor(cursor: str, category: str | None) -> Position:
    """Refuse anything malformed, and a cursor that belongs to another filter."""
    try:
        issued_for, day, created, activity_id = json.loads(
            base64.b64decode(cursor.encode(), altchars=b"-_", validate=True)
        )
        position = (date.fromisoformat(day), datetime.fromisoformat(created), UUID(activity_id))
        if issued_for != category or position[1].tzinfo is None:
            raise ValueError("not a cursor for this list")
    except (ValueError, TypeError, AttributeError):
        raise AppError(
            HTTPStatus.BAD_REQUEST, "INVALID_REQUEST", "The cursor is not valid."
        ) from None
    return position
