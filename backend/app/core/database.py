"""PostgreSQL access. User data is reachable only through user_transaction."""

import logging
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from http import HTTPStatus
from typing import Annotated, Any

from fastapi import Depends, Request
from psycopg import AsyncConnection, Error, OperationalError
from psycopg.rows import DictRow, dict_row
from psycopg_pool import AsyncConnectionPool, PoolTimeout

from app.core.auth import Principal, unauthenticated
from app.core.errors import AppError

logger = logging.getLogger("carbonlite.database")

type Connection = AsyncConnection[DictRow]

_MAX_CONNECTIONS = 10
_CONNECT_TIMEOUT_SECONDS = 5
_READINESS_TIMEOUT_SECONDS = 2
_ACQUIRE_TIMEOUT_SECONDS = 5


class Database:
    def __init__(self, url: str, max_connections: int = _MAX_CONNECTIONS) -> None:
        kwargs: dict[str, Any] = {
            "connect_timeout": _CONNECT_TIMEOUT_SECONDS,
            "application_name": "carbonlite-api",
            "row_factory": dict_row,
        }
        self._pool: AsyncConnectionPool[Connection] = AsyncConnectionPool(
            url,
            min_size=1,
            max_size=max_connections,
            open=False,
            kwargs=kwargs,
            check=AsyncConnectionPool.check_connection,
        )

    async def open(self) -> None:
        # Do not wait: the API should start and report "not ready" during an outage.
        await self._pool.open(wait=False)

    async def close(self) -> None:
        await self._pool.close()

    async def is_ready(self) -> bool:
        try:
            async with self._pool.connection(timeout=_READINESS_TIMEOUT_SECONDS) as connection:
                await connection.execute("SELECT 1")
        except (Error, PoolTimeout) as exc:
            logger.warning("database not ready", extra={"error_type": type(exc).__name__})
            return False
        return True

    @asynccontextmanager
    async def user_transaction(self, principal: Principal) -> AsyncIterator[Connection]:
        """Open a transaction limited to one user's rows by row level security.

        The user ID is set with is_local = true, so it disappears when the
        transaction ends and cannot reach the next user of the connection.
        """
        try:
            async with (
                self._pool.connection(timeout=_ACQUIRE_TIMEOUT_SECONDS) as connection,
                connection.transaction(),
            ):
                await connection.execute(
                    "SELECT set_config('carbonlite.user_id', %s, true)", (str(principal.user_id),)
                )
                cursor = await connection.execute(
                    "SELECT private.session_is_active(%s) AS active", (principal.session_id,)
                )
                row = await cursor.fetchone()
                if row is None or not row["active"]:
                    raise unauthenticated()
                yield connection
        except (OperationalError, PoolTimeout) as exc:
            logger.warning("database unavailable", extra={"error_type": type(exc).__name__})
            raise AppError(
                HTTPStatus.SERVICE_UNAVAILABLE,
                "SERVICE_UNAVAILABLE",
                "The service is temporarily unavailable.",
            ) from None


def _get_database(request: Request) -> Database:
    database: Database = request.app.state.database
    return database


CurrentDatabase = Annotated[Database, Depends(_get_database)]
