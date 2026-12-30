"""Receipts that make a repeated request harmless (REQ-NFR-007)."""

import hashlib
from http import HTTPStatus
from uuid import UUID

from app.core.database import Connection
from app.core.errors import AppError
from app.modules.consumption import repository


async def is_new_operation(connection: Connection, operation_id: UUID, *content: str) -> bool:
    """False for a retry of a change that was already made."""
    digest = hashlib.sha256("\n".join(content).encode()).hexdigest()
    if await repository.start_operation(connection, operation_id, digest):
        return True
    if await repository.operation_hash(connection, operation_id) != digest:
        raise AppError(
            HTTPStatus.CONFLICT,
            "IDEMPOTENCY_CONFLICT",
            "This operation ID was used for a different request.",
        )
    return False
