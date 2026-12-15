"""The single error envelope described in docs/API.md, section 8."""

from collections.abc import Mapping
from http import HTTPStatus

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from starlette.exceptions import HTTPException


class ErrorBody(BaseModel):
    code: str
    message: str
    request_id: str
    details: dict[str, object] | None = None


class ErrorResponse(BaseModel):
    error: ErrorBody


class AppError(Exception):
    """An expected failure with a stable code. The message must be safe to show."""

    def __init__(
        self,
        status: HTTPStatus,
        code: str,
        message: str,
        *,
        details: dict[str, object] | None = None,
        headers: Mapping[str, str] | None = None,
    ) -> None:
        super().__init__(message)
        self.status = status
        self.code = code
        self.message = message
        self.details = details
        self.headers = headers


# Fallbacks for errors raised by the framework. Its own detail text is not forwarded.
_HTTP_ERRORS: dict[int, tuple[str, str]] = {
    400: ("INVALID_REQUEST", "The request is malformed."),
    401: ("AUTH_REQUIRED", "Authentication is required."),
    403: ("FORBIDDEN", "This action is not allowed."),
    404: ("NOT_FOUND", "The resource was not found."),
    405: ("METHOD_NOT_ALLOWED", "This method is not supported here."),
    413: ("PAYLOAD_TOO_LARGE", "The request is too large."),
    422: ("VALIDATION_ERROR", "Some fields are invalid."),
    429: ("RATE_LIMITED", "Too many requests. Try again later."),
    500: ("INTERNAL_ERROR", "An unexpected error occurred."),
    503: ("SERVICE_UNAVAILABLE", "The service is temporarily unavailable."),
}


def error_response(
    status: int,
    request_id: str,
    *,
    code: str | None = None,
    message: str | None = None,
    details: dict[str, object] | None = None,
    headers: Mapping[str, str] | None = None,
) -> JSONResponse:
    default = _HTTP_ERRORS.get(status) or _HTTP_ERRORS[500 if status >= 500 else 400]
    body = ErrorResponse(
        error=ErrorBody(
            code=code or default[0],
            message=message or default[1],
            request_id=request_id,
            details=details,
        )
    )
    return JSONResponse(body.model_dump(), status_code=status, headers=headers)


def _request_id(request: Request) -> str:
    return str(request.state.request_id)


async def _handle_app_error(request: Request, exc: Exception) -> JSONResponse:
    assert isinstance(exc, AppError)  # noqa: S101 - guaranteed by registration
    return error_response(
        exc.status,
        _request_id(request),
        code=exc.code,
        message=exc.message,
        details=exc.details,
        headers=exc.headers,
    )


async def _handle_http_error(request: Request, exc: Exception) -> JSONResponse:
    assert isinstance(exc, HTTPException)  # noqa: S101 - guaranteed by registration
    return error_response(exc.status_code, _request_id(request), headers=exc.headers)


async def _handle_validation_error(request: Request, exc: Exception) -> JSONResponse:
    assert isinstance(exc, RequestValidationError)  # noqa: S101 - guaranteed by registration
    errors = exc.errors()
    if any(error["type"] == "json_invalid" for error in errors):
        return error_response(HTTPStatus.BAD_REQUEST, _request_id(request))
    # Report where and why, never the rejected input or Pydantic's message.
    fields = [{"path": list(error["loc"]), "code": error["type"]} for error in errors]
    return error_response(
        HTTPStatus.UNPROCESSABLE_ENTITY, _request_id(request), details={"fields": fields}
    )


def register_error_handlers(app: FastAPI) -> None:
    app.add_exception_handler(AppError, _handle_app_error)
    app.add_exception_handler(HTTPException, _handle_http_error)
    app.add_exception_handler(RequestValidationError, _handle_validation_error)
