"""Daily totals against the real database (REQ-CALC-006, 010).

Factors here are invented and only usable through the `synthetic_factors` fixture.
"""

from datetime import timedelta

import pytest
from httpx import AsyncClient

from tests.database.conftest import Account, Activate, CreateAccount
from tests.database.test_consumption import (
    Json,
    correct,
    entry_body,
    log,
    patch,
    post,
    remove,
    today,
)
from tests.database.test_transport import log_trip

pytestmark = pytest.mark.anyio

FACTORS = {
    "food.apple": ("0.4", "raw"),
    "transport.bus": ("0.1", "passenger_distance", "passenger-km"),
}


async def footprints(client: AsyncClient, account: Account, days: int = 1) -> list[Json]:
    period = {
        "start_date": (today() - timedelta(days=days - 1)).isoformat(),
        "end_date": (today() + timedelta(days=1)).isoformat(),
    }
    response = await client.get("/v1/footprints", headers=account.headers, params=period)
    assert response.status_code == 200, response.text
    return response.json()["items"]


async def test_the_total_follows_every_change(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    await synthetic_factors(FACTORS)
    account = await create_account()
    assert (await footprints(client, account))[0]["status"] == "empty"

    # 0.5 kg x 0.4 + 20 passenger-km x 0.1 = 0.2 + 2 = 2.2 kg CO2e.
    apple = await log(client, account, amount=500)
    trip = await log_trip(client, account, distance_km=20)
    [day] = await footprints(client, account)
    assert day["status"] == "calculated"
    assert day["kg_co2e"] == pytest.approx(2.2)
    assert [c["kg_co2e"] for c in day["categories"]] == pytest.approx([0.2, 2])
    assert day["sources"][0]["geography"] == "nowhere"

    # 1 kg x 0.4 + 2 = 2.4.
    apple = await correct(client, account, apple, amount=1000)
    assert (await footprints(client, account))[0]["kg_co2e"] == pytest.approx(2.4)

    # A metro trip has no factor: the sum stays, and says that it is partial.
    await log_trip(client, account, mode="metro_tram")
    [day] = await footprints(client, account)
    assert (day["status"], day["uncomputable_count"]) == ("partial", 1)
    assert day["kg_co2e"] == pytest.approx(2.4)
    assert day["missing"] == [{"reason": "unsupported_mode", "count": 1}]

    assert (await remove(client, account, trip)).status_code == 204
    # Moving the apple to yesterday changes both days.
    yesterday = entry_body(today() - timedelta(days=1), amount=1000)
    assert (await patch(client, account, apple, yesterday)).status_code == 200
    before, now = await footprints(client, account, days=2)
    assert (before["status"], before["kg_co2e"]) == ("calculated", pytest.approx(0.4))
    assert (now["status"], now["kg_co2e"]) == ("uncomputable", None)


async def test_a_new_factor_set_completes_the_total(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    account = await create_account()
    await log(client, account, amount=1000)
    assert (await footprints(client, account))[0]["status"] == "uncomputable"

    await synthetic_factors(FACTORS)
    assert (await footprints(client, account))[0]["kg_co2e"] == pytest.approx(0.4)


async def test_days_and_accounts_stay_apart(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    alice, bob = await create_account(), await create_account()
    await log(client, alice)
    old = await post(client, alice, entry_body(today() - timedelta(days=2)))
    assert old.status_code == 201

    days = await footprints(client, alice, days=4)
    assert [day["entry_count"] for day in days] == [0, 1, 0, 1]
    assert days[0]["local_date"] == (today() - timedelta(days=3)).isoformat()
    assert all(day["entry_count"] == 0 for day in await footprints(client, bob, days=4))


@pytest.mark.parametrize("days", [-1, 0, 32])
async def test_the_period_is_bounded(
    client: AsyncClient, create_account: CreateAccount, days: int
) -> None:
    response = await client.get(
        "/v1/footprints",
        headers=(await create_account()).headers,
        params={
            "start_date": today().isoformat(),
            "end_date": (today() + timedelta(days=days)).isoformat(),
        },
    )
    assert response.status_code == 422
