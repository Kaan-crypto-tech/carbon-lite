import pytest
from httpx import AsyncClient

from tests.database.conftest import CreateAccount

pytestmark = pytest.mark.anyio

PROFILE = {
    "language": "tr",
    "country_code": "TR",
    "timezone": "Europe/Istanbul",
    "age_band": "13_17",
}


async def test_profile_lifecycle(client: AsyncClient, create_account: CreateAccount) -> None:
    headers = (await create_account()).headers

    empty = await client.get("/v1/me", headers=headers)
    assert empty.status_code == 200
    assert empty.json() == dict.fromkeys([*PROFILE, "city", "updated_at"]) | {"revision": 0}

    created = await client.patch(
        "/v1/me", headers=headers, json=PROFILE | {"expected_revision": 0, "city": " İzmir "}
    )
    assert created.status_code == 200
    assert created.json()["city"] == "İzmir"
    assert created.json()["revision"] == 1

    changed = await client.patch(
        "/v1/me", headers=headers, json={"expected_revision": 1, "language": "en", "city": None}
    )
    assert changed.json()["language"] == "en"
    assert changed.json()["city"] is None
    assert changed.json()["country_code"] == "TR"
    assert changed.json()["revision"] == 2
    assert (await client.get("/v1/me", headers=headers)).json() == changed.json()


async def test_accounts_see_only_their_own_profile(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    alice, bob = await create_account(), await create_account()
    saved = await client.patch(
        "/v1/me", headers=alice.headers, json=PROFILE | {"expected_revision": 0}
    )
    assert saved.status_code == 200

    assert (await client.get("/v1/me", headers=bob.headers)).json()["revision"] == 0
    # A client cannot name another owner.
    forged = PROFILE | {"expected_revision": 0, "user_id": str(alice.user_id)}
    response = await client.patch("/v1/me", headers=bob.headers, json=forged)
    assert response.status_code == 422
    assert (await client.get("/v1/me", headers=alice.headers)).json() == saved.json()


async def test_outdated_changes_are_rejected(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    headers = (await create_account()).headers
    first = PROFILE | {"expected_revision": 0}
    await client.patch("/v1/me", headers=headers, json=first)
    await client.patch("/v1/me", headers=headers, json={"expected_revision": 1, "city": "Ankara"})

    for outdated in (first, {"expected_revision": 1, "city": "Bursa"}):
        response = await client.patch("/v1/me", headers=headers, json=outdated)
        assert response.status_code == 409
        assert response.json()["error"]["code"] == "REVISION_CONFLICT"
        assert response.json()["error"]["details"] == {"current_revision": 2}
    assert (await client.get("/v1/me", headers=headers)).json()["city"] == "Ankara"


async def test_updating_an_unsaved_profile_is_a_conflict(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    response = await client.patch(
        "/v1/me",
        headers=(await create_account()).headers,
        json={"expected_revision": 3, "city": "Ankara"},
    )

    assert response.status_code == 409
    assert response.json()["error"]["details"] == {"current_revision": 0}


async def test_invalid_profiles(client: AsyncClient, create_account: CreateAccount) -> None:
    headers = (await create_account()).headers
    invalid: list[tuple[dict[str, object], str]] = [
        ({"language": "de"}, "language"),
        ({"language": None}, "language"),
        ({"country_code": "Turkey"}, "country_code"),
        ({"timezone": "Mars/Base"}, "timezone"),
        ({"age_band": "under_13"}, "age_band"),
        ({"city": "x" * 101}, "city"),
        ({"city": "  "}, "city"),
        ({"latitude": 38.4}, "latitude"),
    ]

    for change, field in invalid:
        response = await client.patch(
            "/v1/me", headers=headers, json=PROFILE | {"expected_revision": 0} | change
        )
        assert response.status_code == 422, change
        fields = response.json()["error"]["details"]["fields"]
        assert fields[0]["path"][:2] == ["body", field]

    incomplete = await client.patch(
        "/v1/me", headers=headers, json={"expected_revision": 0, "language": "tr"}
    )
    assert incomplete.status_code == 422
    assert [item["path"][1] for item in incomplete.json()["error"]["details"]["fields"]] == [
        "country_code",
        "timezone",
        "age_band",
    ]
    assert (await client.get("/v1/me", headers=headers)).json()["revision"] == 0


async def test_preferences(client: AsyncClient, create_account: CreateAccount) -> None:
    headers = (await create_account()).headers
    url = "/v1/me/preferences"

    defaults = (await client.get(url, headers=headers)).json()
    assert defaults == {
        "theme": "system",
        "reminder_enabled": True,
        "reminder_weekday": None,
        "reminder_time": None,
        "revision": 0,
        "updated_at": None,
    }

    # Saving nothing but a revision stores exactly the advertised defaults.
    stored = await client.patch(url, headers=headers, json={"expected_revision": 0})
    assert stored.json() | {"revision": 0, "updated_at": None} == defaults

    changes = {"theme": "dark", "reminder_weekday": 7, "reminder_time": "19:30:00"}
    changed = await client.patch(url, headers=headers, json=changes | {"expected_revision": 1})
    assert changed.status_code == 200
    assert changed.json().items() >= (changes | {"revision": 2}).items()

    off = await client.patch(
        url,
        headers=headers,
        json={"expected_revision": 2, "reminder_enabled": False, "reminder_time": None},
    )
    assert off.json()["reminder_enabled"] is False
    assert off.json()["reminder_time"] is None
    for invalid in ({"theme": "blue"}, {"reminder_weekday": 8}, {"reminder_time": "19:30Z"}):
        response = await client.patch(url, headers=headers, json=invalid | {"expected_revision": 3})
        assert response.status_code == 422
