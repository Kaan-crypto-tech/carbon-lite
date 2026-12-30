"""History, concurrent requests and time zones against the real database (P1-05).

Factors here are invented and only usable through the `synthetic_factors` fixture.
"""

import asyncio
from datetime import UTC, date, datetime, timedelta
from typing import Any
from uuid import uuid4
from zoneinfo import ZoneInfo

import pytest
from httpx import AsyncClient
from psycopg import AsyncConnection
from psycopg.rows import DictRow

from tests.database.conftest import Account, Activate, CreateAccount
from tests.database.test_consumption import (
    Json,
    code,
    entries,
    entry_body,
    log,
    patch,
    post,
    remove,
    today,
)
from tests.database.test_footprint import footprints
from tests.database.test_transport import log_trip

pytestmark = pytest.mark.anyio


async def page(client: AsyncClient, account: Account, **params: Any) -> Json:  # noqa: ANN401
    response = await client.get("/v1/consumption/history", headers=account.headers, params=params)
    assert response.status_code == 200, response.text
    return response.json()


async def all_pages(client: AsyncClient, account: Account, **params: Any) -> list[str]:  # noqa: ANN401
    found, cursor = [], None
    for _ in range(20):
        result = await page(client, account, **params, **({"cursor": cursor} if cursor else {}))
        found += [item["id"] for item in result["items"]]
        cursor = result["next_cursor"]
        if cursor is None:
            return found
    pytest.fail("the history does not end")


async def move(admin: AsyncConnection[DictRow], entry: Json, day: date) -> None:
    await admin.execute(
        "UPDATE app.activities SET local_date = %s WHERE id = %s", (day, entry["id"])
    )


async def test_pages_reach_every_entry_once_newest_first(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    assert await page(client, account) == {"items": [], "next_cursor": None}
    created = [await log(client, account, amount=number) for number in range(1, 8)]
    # Days ago: 400, 400, 40, 1, 1, 0, 0. Far beyond the period of the log.
    for entry, age in zip(created, (400, 400, 40, 1, 1, 0, 0), strict=True):
        await move(admin, entry, today() - timedelta(days=age))
    # The same creation time leaves only the ID to decide.
    await admin.execute(
        "UPDATE app.activities SET created_at = '2026-01-01' WHERE id = ANY(%s)",
        ([created[3]["id"], created[4]["id"]],),
    )
    tied = sorted((created[3]["id"], created[4]["id"]), reverse=True)
    expected = [created[6]["id"], created[5]["id"], *tied]
    expected += [created[2]["id"], created[1]["id"], created[0]["id"]]

    for limit in (1, 2, 3, 7, 100):
        assert await all_pages(client, account, limit=limit) == expected


async def test_filters_by_category(client: AsyncClient, create_account: CreateAccount) -> None:
    account = await create_account()
    meal, trip = await log(client, account), await log_trip(client, account)
    second = await log(client, account)
    assert await all_pages(client, account, category="food", limit=1) == [second["id"], meal["id"]]
    assert await all_pages(client, account, category="transport") == [trip["id"]]

    cursor = (await page(client, account, category="food", limit=1))["next_cursor"]
    for params in ({"cursor": cursor}, {"cursor": "nonsense"}):
        response = await client.get(
            "/v1/consumption/history", headers=account.headers, params=params
        )
        assert code(response) == (400, "INVALID_REQUEST")
    for params in ({"limit": 0}, {"limit": 101}, {"category": "energy"}):
        response = await client.get(
            "/v1/consumption/history", headers=account.headers, params=params
        )
        assert response.status_code == 422


async def test_changes_between_pages_repeat_and_skip_nothing(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    old = [await log(client, account) for _ in range(4)]
    first = await page(client, account, limit=2)
    # A new entry goes to the top, and the entry the cursor names is deleted.
    await log(client, account)
    assert (await remove(client, account, first["items"][1])).status_code == 204

    rest = await page(client, account, limit=2, cursor=first["next_cursor"])
    assert [item["id"] for item in rest["items"]] == [old[1]["id"], old[0]["id"]]


async def test_a_cursor_opens_nobody_elses_history(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    alice, bob = await create_account(), await create_account()
    for _ in range(3):
        await log(client, alice)
    cursor = (await page(client, alice, limit=1))["next_cursor"]
    assert await page(client, bob) == {"items": [], "next_cursor": None}
    assert (await page(client, bob, cursor=cursor))["items"] == []


async def test_an_old_entry_can_only_be_deleted(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    entry = await log(client, account)
    day = today() - timedelta(days=100)
    await move(admin, entry, day)
    assert code(await patch(client, account, entry, entry_body(day))) == (409, "EDIT_WINDOW_CLOSED")
    assert (await remove(client, account, entry)).status_code == 204
    assert (await page(client, account))["items"] == []


async def test_identical_requests_at_once_make_one_entry(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    body = {"id": str(uuid4())} | entry_body()
    answers = await asyncio.gather(*(post(client, account, body) for _ in range(6)))
    assert {answer.status_code for answer in answers} == {201}
    assert len(await entries(client, account)) == 1

    entry = answers[0].json()
    update = entry_body(amount=5)
    changes = await asyncio.gather(*(patch(client, account, entry, update) for _ in range(6)))
    assert {(c.status_code, c.json()["revision"]) for c in changes} == {(200, 2)}


async def test_different_changes_at_once_keep_exactly_one(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    entry = await log(client, account)
    changes = await asyncio.gather(
        *(patch(client, account, entry, entry_body(amount=n)) for n in range(1, 6))
    )
    assert sorted(c.status_code for c in changes) == [200, 409, 409, 409, 409]
    [stored] = await entries(client, account)
    winner = next(c for c in changes if c.status_code == 200)
    assert stored == winner.json()

    # A meal and a whole-day total of one food, sent together.
    pair = await asyncio.gather(
        *(
            post(client, account, entry_body(food_key="rice", meal=meal))
            for meal in ("lunch", "whole_day")
        )
    )
    assert sorted(answer.status_code for answer in pair) == [201, 409]


async def test_screens_that_load_together_calculate_once(
    client: AsyncClient,
    create_account: CreateAccount,
    synthetic_factors: Activate,
    admin: AsyncConnection[DictRow],
) -> None:
    account = await create_account()
    logged = [await log(client, account, amount=1000) for _ in range(5)]
    await synthetic_factors({"food.apple": ("0.4", "raw")})

    results = await asyncio.gather(
        *(footprints(client, account) for _ in range(3)),
        *(entries(client, account) for _ in range(3)),
        *(page(client, account) for _ in range(3)),
    )

    assert [days[0]["kg_co2e"] for days in results[:3]] == pytest.approx([2, 2, 2])
    assert all(item["result"]["kg_co2e"] == 0.4 for item in results[8]["items"])
    cursor = await admin.execute(
        "SELECT count(*) AS runs, count(*) FILTER (WHERE is_current) AS current"
        " FROM app.calculation_runs WHERE activity_id = ANY(%s)",
        ([entry["id"] for entry in logged],),
    )
    assert await cursor.fetchone() == {"runs": 10, "current": 5}


async def test_a_journey_does_not_move_or_lock_an_entry(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    # The furthest calendars are always on different days: 25 hours apart.
    east, west = "Pacific/Kiritimati", "Pacific/Pago_Pago"
    there = datetime.now(UTC).astimezone(ZoneInfo(east)).date()
    assert there > datetime.now(UTC).astimezone(ZoneInfo(west)).date()
    entry = (await post(client, account, entry_body(there) | {"timezone": east})).json()

    # Back in the west that day is still tomorrow, but the entry stays correctable.
    changed = await patch(client, account, entry, entry_body(there, amount=1) | {"timezone": west})
    assert changed.status_code == 200, changed.text
    assert changed.json()["local_date"] == there.isoformat()
    assert changed.json()["timezone"] == east
    # A new entry for tomorrow is still refused.
    refused = await post(client, account, entry_body(there) | {"timezone": west})
    assert refused.status_code == 422

    # Moving it to a day of the new calendar takes that calendar.
    here = datetime.now(UTC).astimezone(ZoneInfo(west)).date()
    moved = await patch(client, account, changed.json(), entry_body(here) | {"timezone": west})
    assert (moved.status_code, moved.json()["timezone"]) == (200, west)

    # A time zone in the request cannot reopen an entry that has closed.
    closed = there - timedelta(days=8)
    await admin.execute(
        "UPDATE app.activities SET local_date = %s, timezone = %s WHERE id = %s",
        (closed, east, entry["id"]),
    )
    for day in (closed, here):
        answer = await patch(client, account, moved.json(), entry_body(day) | {"timezone": west})
        assert code(answer) == (409, "EDIT_WINDOW_CLOSED")
