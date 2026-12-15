import asyncio
import base64
import hashlib
import hmac
import json
import time
from typing import Any
from uuid import uuid4

import httpx
import jwt
import pytest
from cryptography.hazmat.primitives.asymmetric import ec
from jwt.algorithms import ECAlgorithm

from app.core import auth
from app.core.auth import TokenVerifier
from app.core.errors import AppError

pytestmark = pytest.mark.anyio

ISSUER = "http://auth.test/auth/v1"


class KeyServer:
    """A stand-in for the Supabase key endpoint."""

    def __init__(self) -> None:
        self.keys: dict[str, ec.EllipticCurvePrivateKey] = {}
        self.requests = 0
        self.available = True
        self.add("key-1")

    def add(self, key_id: str) -> None:
        self.keys[key_id] = ec.generate_private_key(ec.SECP256R1())

    def __call__(self, request: httpx.Request) -> httpx.Response:
        self.requests += 1
        if not self.available:
            return httpx.Response(500)
        assert str(request.url) == f"{ISSUER}/.well-known/jwks.json"
        keys = [
            ECAlgorithm.to_jwk(key.public_key(), as_dict=True) | {"kid": key_id, "alg": "ES256"}
            for key_id, key in self.keys.items()
        ]
        return httpx.Response(200, json={"keys": keys})


def claims(**changes: object) -> dict[str, Any]:
    now = int(time.time())
    values: dict[str, Any] = {
        "iss": ISSUER,
        "aud": "authenticated",
        "sub": str(uuid4()),
        "session_id": str(uuid4()),
        "role": "authenticated",
        "is_anonymous": False,
        "iat": now,
        "exp": now + 3600,
    }
    values.update(changes)
    return {name: value for name, value in values.items() if value is not None}


@pytest.fixture
def server() -> KeyServer:
    return KeyServer()


@pytest.fixture
def verifier(server: KeyServer) -> TokenVerifier:
    return TokenVerifier(ISSUER, transport=httpx.MockTransport(server))


def sign(server: KeyServer, key_id: str = "key-1", **changes: object) -> str:
    return jwt.encode(
        claims(**changes), server.keys[key_id], algorithm="ES256", headers={"kid": key_id}
    )


def sign_with_shared_secret(secret: str, headers: dict[str, str]) -> str:
    """Build the token by hand, because PyJWT refuses to sign with a public key."""

    def encode(data: bytes) -> str:
        return base64.urlsafe_b64encode(data).rstrip(b"=").decode()

    header = encode(json.dumps({"alg": "HS256", "typ": "JWT", **headers}).encode())
    signed = f"{header}.{encode(json.dumps(claims()).encode())}"
    return f"{signed}.{encode(hmac.digest(secret.encode(), signed.encode(), hashlib.sha256))}"


async def rejected_status(verifier: TokenVerifier, token: str) -> int:
    with pytest.raises(AppError) as error:
        await verifier.verify(token)
    return error.value.status


async def test_valid_token(verifier: TokenVerifier, server: KeyServer) -> None:
    user_id = uuid4()

    principal = await verifier.verify(sign(server, sub=str(user_id)))
    await verifier.verify(sign(server))

    assert principal.user_id == user_id
    assert server.requests == 1


@pytest.mark.parametrize(
    "changes",
    [
        {"exp": int(time.time()) - 60},
        {"iss": "http://other.test/auth/v1"},
        {"aud": "other"},
        {"role": "service_role"},
        {"role": None},
        {"is_anonymous": True},
        {"exp": None},
        {"sub": None},
        {"session_id": None},
        {"sub": "not-a-uuid"},
        {"session_id": 7},
    ],
)
async def test_unacceptable_claims(
    verifier: TokenVerifier, server: KeyServer, changes: dict[str, object]
) -> None:
    assert await rejected_status(verifier, sign(server, **changes)) == 401


async def test_forged_tokens(verifier: TokenVerifier, server: KeyServer) -> None:
    other_key = ec.generate_private_key(ec.SECP256R1())
    headers = {"kid": "key-1"}
    public_key = ECAlgorithm.to_jwk(server.keys["key-1"].public_key(), as_dict=False)
    valid = sign(server)

    forged = [
        jwt.encode(claims(), other_key, algorithm="ES256", headers=headers),
        jwt.encode(claims(), None, algorithm="none", headers=headers),
        # Algorithm confusion: the public key used as a shared secret.
        sign_with_shared_secret(public_key, headers),
        jwt.encode(claims(), server.keys["key-1"], algorithm="ES256"),
        valid[:-4] + ("AAAA" if not valid.endswith("AAAA") else "BBBB"),
        "not-a-token",
        "",
    ]

    for token in forged:
        assert await rejected_status(verifier, token) == 401


async def test_simultaneous_first_requests_share_one_key_fetch(server: KeyServer) -> None:
    async def slow(request: httpx.Request) -> httpx.Response:
        await asyncio.sleep(0.05)
        return server(request)

    verifier = TokenVerifier(ISSUER, transport=httpx.MockTransport(slow))

    await asyncio.gather(*(verifier.verify(sign(server)) for _ in range(5)))

    assert server.requests == 1


async def test_unknown_key_ids_cannot_flood_the_key_server(
    verifier: TokenVerifier, server: KeyServer
) -> None:
    await verifier.verify(sign(server))

    for number in range(5):
        token = jwt.encode(
            claims(), server.keys["key-1"], algorithm="ES256", headers={"kid": f"unknown-{number}"}
        )
        assert await rejected_status(verifier, token) == 401

    assert server.requests == 1


async def test_rotated_key_is_fetched(
    verifier: TokenVerifier, server: KeyServer, monkeypatch: pytest.MonkeyPatch
) -> None:
    await verifier.verify(sign(server))
    server.add("key-2")
    monkeypatch.setattr(auth, "_KEY_MIN_REFRESH_SECONDS", 0)

    await verifier.verify(sign(server, "key-2"))

    assert server.requests == 2


async def test_key_server_outage(
    verifier: TokenVerifier, server: KeyServer, monkeypatch: pytest.MonkeyPatch
) -> None:
    server.available = False
    assert await rejected_status(verifier, sign(server)) == 503

    monkeypatch.setattr(auth, "_KEY_MIN_REFRESH_SECONDS", 0)
    server.available = True
    await verifier.verify(sign(server))

    # Known keys keep working while the key server is down.
    monkeypatch.setattr(auth, "_KEY_MAX_AGE_SECONDS", -1)
    server.available = False
    await verifier.verify(sign(server))
