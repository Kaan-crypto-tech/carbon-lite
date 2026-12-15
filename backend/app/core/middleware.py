"""Request IDs, request logs and the last line of defence for unexpected errors."""

import logging
import time
from uuid import uuid4

from starlette.datastructures import MutableHeaders
from starlette.types import ASGIApp, Message, Receive, Scope, Send

from app.core.errors import error_response
from app.core.logging import format_location

REQUEST_ID_HEADER = "X-Request-ID"

logger = logging.getLogger("carbonlite.request")


class RequestContextMiddleware:
    def __init__(self, app: ASGIApp) -> None:
        self._app = app

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self._app(scope, receive, send)
            return

        # Always generated here: a client-supplied ID could forge log entries.
        request_id = str(uuid4())
        scope.setdefault("state", {})["request_id"] = request_id
        started = time.perf_counter()
        status: int | None = None

        async def send_with_request_id(message: Message) -> None:
            nonlocal status
            if message["type"] == "http.response.start":
                status = message["status"]
                MutableHeaders(scope=message)[REQUEST_ID_HEADER] = request_id
            await send(message)

        try:
            await self._app(scope, receive, send_with_request_id)
        except Exception as exc:
            # The exception text may contain user data, so only its type is logged.
            logger.error(
                "unhandled error",
                extra={
                    "request_id": request_id,
                    "error_type": type(exc).__name__,
                    "error_location": format_location(exc.__traceback__),
                },
            )
            if status is not None:
                # Too late for an error response. Abort without the original text.
                raise RuntimeError("response aborted after an unhandled error") from None
            await error_response(500, request_id)(scope, receive, send_with_request_id)
        finally:
            # The route template is logged instead of the path, which may hold IDs.
            route = getattr(scope.get("route"), "path", "unmatched")
            logger.info(
                "request",
                extra={
                    "request_id": request_id,
                    "method": scope["method"],
                    "route": route,
                    "status": status,
                    "duration_ms": round((time.perf_counter() - started) * 1000, 1),
                },
            )
