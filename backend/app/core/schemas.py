"""Shared request model settings and documented error responses."""

from typing import Any

from pydantic import BaseModel, ConfigDict, Field

from app.core.errors import ErrorResponse

# Documents the shared envelope in place of FastAPI's default validation model.
AUTHENTICATED_RESPONSES: dict[int | str, dict[str, Any]] = {
    status: {"model": ErrorResponse} for status in (400, 401, 422, 503)
}
CONFLICT_RESPONSE: dict[int | str, dict[str, Any]] = {409: {"model": ErrorResponse}}


class RequestModel(BaseModel):
    """Rejects unknown fields, so a misspelled or forbidden field is never ignored."""

    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


def omittable() -> Any:  # noqa: ANN401 - mirrors pydantic.Field
    """A field that may be left out of a PATCH but may not be null.

    The default only marks it as optional. Read values with exclude_unset.
    """
    return Field(default=None, json_schema_extra=lambda schema: schema.pop("default", None))


class UpdateRequest(RequestModel):
    expected_revision: int = Field(
        ge=0, description="The revision that was read. 0 if nothing has been saved yet."
    )

    def changes(self) -> dict[str, Any]:
        return self.model_dump(exclude_unset=True, exclude={"expected_revision"})
