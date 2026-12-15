import json
import logging
import sys

import pytest

from app.core.logging import JsonFormatter, configure_logging


def test_formatter_writes_allowed_fields_only() -> None:
    record = logging.makeLogRecord(
        {"name": "test", "levelname": "INFO", "msg": "hello", "status": 200, "token": "hidden"}
    )

    entry = json.loads(JsonFormatter().format(record))

    assert entry["message"] == "hello"
    assert entry["status"] == 200
    assert "token" not in entry


def test_formatter_leaves_out_exception_text() -> None:
    try:
        raise ValueError("hidden")
    except ValueError:
        record = logging.makeLogRecord({"msg": "failed", "exc_info": sys.exc_info()})

    output = JsonFormatter().format(record)

    assert json.loads(output)["error_type"] == "ValueError"
    assert "hidden" not in output


@pytest.mark.usefixtures("restore_logging")
def test_server_logs_are_structured_and_access_log_is_off(
    capsys: pytest.CaptureFixture[str],
) -> None:
    configure_logging()

    logging.getLogger("uvicorn.error").info("started")
    logging.getLogger("uvicorn.access").info("GET /?token=hidden")

    lines = capsys.readouterr().out.splitlines()
    assert [json.loads(line)["message"] for line in lines] == ["started"]
