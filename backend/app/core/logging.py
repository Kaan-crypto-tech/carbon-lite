"""Structured JSON logs that leave out request content and exception messages."""

import json
import logging
import sys
import traceback
from datetime import UTC, datetime
from types import TracebackType

# Only these record attributes are written, so a new field is a deliberate choice.
_ALLOWED_FIELDS = (
    "request_id",
    "method",
    "route",
    "status",
    "duration_ms",
    "error_type",
    "error_location",
)


class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        entry: dict[str, object] = {
            "time": datetime.fromtimestamp(record.created, UTC).isoformat(),
            "level": record.levelname,
            "logger": record.name,
            "message": record.getMessage(),
        }
        if record.exc_info and record.exc_info[0]:
            entry["error_type"] = record.exc_info[0].__name__
            entry["error_location"] = format_location(record.exc_info[2])
        for field in _ALLOWED_FIELDS:
            if hasattr(record, field):
                entry[field] = getattr(record, field)
        return json.dumps(entry, ensure_ascii=False)


def format_location(tb: TracebackType | None) -> list[str]:
    """Describe where an error happened without its message or source values."""
    return [
        f"{frame.filename}:{frame.lineno} {frame.name}" for frame in traceback.extract_tb(tb)[-5:]
    ]


def configure_logging() -> None:
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(JsonFormatter())
    root = logging.getLogger()
    root.handlers = [handler]
    root.setLevel(logging.INFO)

    # Uvicorn installs its own handlers before loading the app. Route them here.
    for name in ("uvicorn", "uvicorn.error"):
        logger = logging.getLogger(name)
        logger.handlers = []
        logger.propagate = True
    # Its access log contains query strings. RequestContextMiddleware replaces it.
    access = logging.getLogger("uvicorn.access")
    access.handlers = []
    access.propagate = False
