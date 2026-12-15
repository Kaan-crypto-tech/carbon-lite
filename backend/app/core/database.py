"""PostgreSQL connection pool."""

import logging

from psycopg import AsyncConnection, Error
from psycopg_pool import AsyncConnectionPool, PoolTimeout

logger = logging.getLogger("carbonlite.database")

_MAX_CONNECTIONS = 10
_CONNECT_TIMEOUT_SECONDS = 5
_READINESS_TIMEOUT_SECONDS = 2


class Database:
    def __init__(self, url: str) -> None:
        self._pool: AsyncConnectionPool[AsyncConnection] = AsyncConnectionPool(
            url,
            min_size=1,
            max_size=_MAX_CONNECTIONS,
            open=False,
            kwargs={
                "connect_timeout": _CONNECT_TIMEOUT_SECONDS,
                "application_name": "carbonlite-api",
            },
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
