"""Verification of Supabase access tokens against the published signing keys."""

import asyncio
import logging
import time
from dataclasses import dataclass
from http import HTTPStatus
from typing import Annotated
from uuid import UUID

import httpx
import jwt
from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.errors import AppError

logger = logging.getLogger("carbonlite.auth")

# Asymmetric algorithms only: the API never holds a key that could sign tokens.
_ALGORITHMS = ["ES256", "RS256"]
_AUDIENCE = "authenticated"
_CLOCK_LEEWAY_SECONDS = 10
_KEY_MAX_AGE_SECONDS = 600
# Limits how often tokens with invented key IDs can make the API fetch keys.
_KEY_MIN_REFRESH_SECONDS = 30
_KEY_FETCH_TIMEOUT_SECONDS = 5


@dataclass(frozen=True)
class Principal:
    """A verified token. The session itself is checked by Database.user_transaction."""

    user_id: UUID
    session_id: UUID


def unauthenticated() -> AppError:
    return AppError(
        HTTPStatus.UNAUTHORIZED,
        "AUTH_REQUIRED",
        "Authentication is required.",
        headers={"WWW-Authenticate": "Bearer"},
    )


class TokenVerifier:
    def __init__(self, issuer: str, transport: httpx.AsyncBaseTransport | None = None) -> None:
        self._issuer = issuer
        self._client = httpx.AsyncClient(timeout=_KEY_FETCH_TIMEOUT_SECONDS, transport=transport)
        self._keys: dict[str, jwt.PyJWK] = {}
        self._attempted_at: float | None = None
        self._fetched_at: float | None = None
        self._lock = asyncio.Lock()

    async def close(self) -> None:
        await self._client.aclose()

    async def verify(self, token: str) -> Principal:
        try:
            key = await self._signing_key(jwt.get_unverified_header(token).get("kid"))
            claims = jwt.decode(
                token,
                key,
                algorithms=_ALGORITHMS,
                audience=_AUDIENCE,
                issuer=self._issuer,
                leeway=_CLOCK_LEEWAY_SECONDS,
                options={"require": ["exp", "iat", "iss", "aud", "sub", "session_id"]},
            )
            if claims.get("role") != "authenticated" or claims.get("is_anonymous"):
                raise unauthenticated()
            return Principal(user_id=UUID(claims["sub"]), session_id=UUID(claims["session_id"]))
        except (jwt.InvalidTokenError, ValueError, TypeError, AttributeError):
            raise unauthenticated() from None

    async def _signing_key(self, key_id: object) -> jwt.PyJWK:
        if not isinstance(key_id, str):
            raise unauthenticated()
        if self._needs_refresh(key_id):
            async with self._lock:
                # Another request may have refreshed the keys while this one waited.
                if self._needs_refresh(key_id):
                    await self._refresh()
        if self._fetched_at is None:
            raise AppError(
                HTTPStatus.SERVICE_UNAVAILABLE,
                "SERVICE_UNAVAILABLE",
                "The service is temporarily unavailable.",
            )
        if key_id not in self._keys:
            raise unauthenticated()
        return self._keys[key_id]

    def _needs_refresh(self, key_id: str) -> bool:
        now = time.monotonic()
        if self._attempted_at is not None and now - self._attempted_at < _KEY_MIN_REFRESH_SECONDS:
            return False
        expired = self._fetched_at is None or now - self._fetched_at > _KEY_MAX_AGE_SECONDS
        return expired or key_id not in self._keys

    async def _refresh(self) -> None:
        try:
            response = await self._client.get(f"{self._issuer}/.well-known/jwks.json")
            response.raise_for_status()
            keys = {
                key.key_id: key
                for key in jwt.PyJWKSet.from_dict(response.json()).keys
                if key.key_id and key.algorithm_name in _ALGORITHMS
            }
        except (httpx.HTTPError, jwt.PyJWTError, ValueError, AttributeError) as exc:
            # Keep known keys during an outage: tokens they signed are still valid.
            logger.warning("signing keys not refreshed", extra={"error_type": type(exc).__name__})
        else:
            self._keys = keys
            self._fetched_at = time.monotonic()
        finally:
            # Set only now: requests that arrive during a fetch must wait for it.
            self._attempted_at = time.monotonic()


_bearer = HTTPBearer(auto_error=False, description="Supabase access token")


async def get_principal(
    request: Request,
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> Principal:
    if credentials is None:
        raise unauthenticated()
    verifier: TokenVerifier = request.app.state.token_verifier
    return await verifier.verify(credentials.credentials)


CurrentPrincipal = Annotated[Principal, Depends(get_principal)]
