"""Favourites and routines against the real database (REQ-LOG-006, REQ-DATA-003)."""

import asyncio
from datetime import timedelta
from typing import Any
from uuid import uuid4

import pytest
from httpx import AsyncClient, Response
from psycopg import AsyncConnection
from psycopg.errors import CheckViolation, UniqueViolation
from psycopg.rows import DictRow

from tests.database.conftest import Account, CreateAccount
from tests.database.test_consumption import Json, code, entries, entry_body, patch, post, today
from tests.database.test_flights import flight
from tests.database.test_footprint import footprints

pytestmark = pytest.mark.anyio

APPLE = {"food_key": "apple", "meal": "breakfast", "amount": 200, "unit": "g"}


def routine_body(**changes: Any) -> Json:  # noqa: ANN401
    return {
        "operation_id": str(uuid4()),
        "name": "Breakfast",
        "weekdays": [1, 2, 3, 4, 5],
        "provenance": "approximate",
        "food": APPLE,
    } | changes


async def post_routine(client: AsyncClient, account: Account, body: Json) -> Response:
    return await client.post(
        "/v1/routines", headers=account.headers, json={"id": str(uuid4())} | body
    )


async def save_routine(client: AsyncClient, account: Account, **changes: Any) -> Json:  # noqa: ANN401
    response = await post_routine(client, account, routine_body(**changes))
    assert response.status_code == 201, response.text
    return response.json()


async def routines(client: AsyncClient, account: Account) -> list[Json]:
    response = await client.get("/v1/routines", headers=account.headers)
    assert response.status_code == 200, response.text
    return response.json()["items"]


async def change(client: AsyncClient, account: Account, routine: Json, body: Json) -> Response:
    return await client.patch(
        f"/v1/routines/{routine['id']}",
        headers=account.headers,
        json={"expected_revision": routine["revision"]} | body,
    )


async def remove_routine(client: AsyncClient, account: Account, routine: Json) -> Response:
    return await client.delete(
        f"/v1/routines/{routine['id']}",
        headers=account.headers,
        params={"operation_id": str(uuid4()), "expected_revision": routine["revision"]},
    )


async def test_a_routine_is_not_an_entry(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    routine = await save_routine(client, account, weekdays=[7, 1, 1], name="  Sunday  ")
    assert (routine["name"], routine["weekdays"], routine["revision"]) == ("Sunday", [1, 7], 1)
    assert routine["food"] == APPLE
    assert routine["transport"] is None
    assert await routines(client, account) == [routine]
    # Saving it logs nothing.
    assert await entries(client, account) == []
    assert (await footprints(client, account))[0]["status"] == "empty"


async def test_a_flight_keeps_the_names_of_its_airports(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    walk = {"mode": "walking", "distance_km": 1.5, "instead_of": {"mode": "bus"}}
    await save_routine(client, account, name="b", weekdays=[], food=None, transport=flight())
    await save_routine(client, account, name="a", food=None, transport=walk)
    first, second = await routines(client, account)
    assert first["transport"]["instead_of"]["mode"] == "bus"
    assert first["transport"]["distance_km"] == 1.5
    assert second["transport"]["flight"]["destination"]["city"] == "Ankara"
    assert second["weekdays"] == []


async def test_a_routine_is_answered_once_a_day(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    routine = await save_routine(client, account)
    answer = entry_body(**APPLE) | {"provenance": "approximate", "routine_id": routine["id"]}
    first = await post(client, account, answer)
    assert first.status_code == 201, first.text
    assert first.json()["routine_id"] == routine["id"]
    # Confirming does not turn an estimate into a measurement.
    assert first.json()["provenance"] == "approximate"

    again = await post(client, account, answer | {"operation_id": str(uuid4())})
    assert code(again) == (409, "ROUTINE_ALREADY_LOGGED")
    assert again.json()["error"]["details"] == {"existing_activity_id": first.json()["id"]}
    yesterday = answer | {
        "operation_id": str(uuid4()),
        "local_date": (today() - timedelta(days=1)).isoformat(),
    }
    assert (await post(client, account, yesterday)).status_code == 201


async def test_taps_at_the_same_moment_make_one_entry(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    routine = await save_routine(client, account)
    answers = await asyncio.gather(
        *(
            post(client, account, entry_body(**APPLE) | {"routine_id": routine["id"]})
            for _ in range(5)
        )
    )
    assert sorted(a.status_code for a in answers) == [201, 409, 409, 409, 409]
    assert len(await entries(client, account)) == 1


async def test_moving_an_entry_frees_its_day(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    routine = await save_routine(client, account)
    answer = entry_body(**APPLE) | {"routine_id": routine["id"]}
    entry = (await post(client, account, answer)).json()

    same_day = await patch(client, account, entry, entry_body(amount=5))
    assert same_day.json()["routine_id"] == routine["id"]
    moved = await patch(
        client, account, same_day.json(), entry_body(today() - timedelta(days=1), amount=5)
    )
    assert moved.json()["routine_id"] is None
    second = await post(client, account, answer | {"operation_id": str(uuid4())})
    assert second.status_code == 201


async def test_changing_or_deleting_a_routine_leaves_entries_alone(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    routine = await save_routine(client, account)
    entry = (
        await post(client, account, entry_body(**APPLE) | {"routine_id": routine["id"]})
    ).json()

    body = routine_body(name="Light", food=APPLE | {"amount": 50})
    changed = await change(client, account, routine, body)
    assert (changed.status_code, changed.json()["revision"]) == (200, 2)
    assert (await change(client, account, routine, body)).json() == changed.json()
    stale = await change(client, account, routine, routine_body())
    assert code(stale) == (409, "REVISION_CONFLICT")
    assert await entries(client, account) == [entry]

    trip = routine_body(food=None, transport={"mode": "bus", "distance_km": 3})
    mixed = await change(client, account, changed.json(), trip)
    assert mixed.json()["error"]["details"]["fields"][0]["code"] == "category_mismatch"

    assert (await remove_routine(client, account, changed.json())).status_code == 204
    assert await routines(client, account) == []
    assert await entries(client, account) == [entry | {"routine_id": None}]


@pytest.mark.parametrize(
    ("changes", "path"),
    [
        ({"food": APPLE | {"food_key": "unicorn"}}, ["body", "food", "food_key"]),
        (
            {"food": None, "transport": {"mode": "bus", "distance_km": 1, "occupants": 2}},
            ["body", "transport", "occupants"],
        ),
        ({"name": "   "}, ["body", "name"]),
        ({"name": "x" * 61}, ["body", "name"]),
        ({"weekdays": [0]}, ["body", "weekdays", 0]),
        ({"weekdays": [8]}, ["body", "weekdays", 0]),
        ({"food": None}, ["body"]),
    ],
)
async def test_refuses_what_could_not_be_logged(
    client: AsyncClient, create_account: CreateAccount, changes: Json, path: list[str | int]
) -> None:
    account = await create_account()
    response = await post_routine(client, account, routine_body(**changes))
    assert response.status_code == 422, response.text
    assert response.json()["error"]["details"]["fields"][0]["path"] == path
    assert await routines(client, account) == []


async def test_retries_and_the_limit(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    body = {"id": str(uuid4())} | routine_body()
    first, second = [await post_routine(client, account, body) for _ in range(2)]
    assert first.json() == second.json()
    await admin.execute(
        "INSERT INTO app.routines (id, user_id, name, category, entry, provenance)"
        " SELECT gen_random_uuid(), user_id, 'copy', category, entry, provenance"
        " FROM app.routines, generate_series(1, 48) WHERE id = %s",
        (body["id"],),
    )
    # One place is left for two requests at once.
    pair = await asyncio.gather(*(post_routine(client, account, routine_body()) for _ in range(2)))
    assert sorted(a.status_code for a in pair) == [201, 409]
    assert len(await routines(client, account)) == 50
    assert code(await post_routine(client, account, routine_body())) == (
        409,
        "ROUTINE_LIMIT_REACHED",
    )


async def test_accounts_stay_apart(client: AsyncClient, create_account: CreateAccount) -> None:
    alice, bob = await create_account(), await create_account()
    routine = await save_routine(client, alice)
    assert await routines(client, bob) == []
    assert code(await change(client, bob, routine, routine_body())) == (404, "NOT_FOUND")
    assert code(await remove_routine(client, bob, routine)) == (404, "NOT_FOUND")
    answer = await post(client, bob, entry_body() | {"routine_id": routine["id"]})
    assert answer.json()["error"]["details"]["fields"][0]["code"] == "unknown_routine"
    taken = await post_routine(client, bob, routine_body() | {"id": routine["id"]})
    assert code(taken) == (409, "IDEMPOTENCY_CONFLICT")
    assert await routines(client, alice) == [routine]


async def test_the_database_guards_days_and_answers(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    routine = await save_routine(client, account)
    with pytest.raises(CheckViolation):
        await admin.execute(
            "UPDATE app.routines SET weekdays = '{9}' WHERE id = %s", (routine["id"],)
        )
    for _ in range(2):
        assert (await post(client, account, entry_body())).status_code == 201
    with pytest.raises(UniqueViolation):
        await admin.execute(
            "UPDATE app.activities SET routine_id = %s WHERE user_id = %s",
            (routine["id"], account.user_id),
        )
