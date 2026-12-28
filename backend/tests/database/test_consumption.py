"""Food logging against the real database (REQ-FOOD-001, 003, REQ-CALC-007, 010).

Emission factors here are invented. They are marked synthetic, which the
application refuses; only the `synthetic_factors` fixture lets them through.
"""

from collections.abc import AsyncIterator, Awaitable, Callable
from datetime import UTC, date, datetime, timedelta
from functools import partial
from typing import Any
from uuid import uuid4

import pytest
from httpx import AsyncClient, Response
from psycopg import AsyncConnection
from psycopg.errors import CheckViolation, InsufficientPrivilege, RaiseException
from psycopg.rows import DictRow

from app.core.auth import TokenVerifier
from app.core.config import Settings
from app.core.database import Database
from app.modules.carbon.factors import FactorSet
from app.modules.science import service as science
from tests.database.conftest import Account, CreateAccount

pytestmark = pytest.mark.anyio

type Json = dict[str, Any]
type Activate = Callable[[dict[str, tuple[str, str]]], Awaitable[None]]


def today() -> date:
    return datetime.now(UTC).date()


def entry_body(day: date | None = None, **food: Any) -> Json:  # noqa: ANN401
    return {
        "operation_id": str(uuid4()),
        "local_date": (day or today()).isoformat(),
        "timezone": "UTC",
        "provenance": "user_reported",
        "food": {"food_key": "apple", "meal": "snack", "amount": 200, "unit": "g"} | food,
    }


async def post(client: AsyncClient, account: Account, body: Json) -> Response:
    return await client.post(
        "/v1/consumption",
        headers=account.headers,
        json={"id": str(uuid4()), "category": "food"} | body,
    )


async def log(client: AsyncClient, account: Account, **food: Any) -> Json:  # noqa: ANN401
    response = await post(client, account, entry_body(**food))
    assert response.status_code == 201, response.text
    return response.json()


async def patch(client: AsyncClient, account: Account, entry: Json, body: Json) -> Response:
    return await client.patch(
        f"/v1/consumption/{entry['id']}",
        headers=account.headers,
        json={"expected_revision": entry["revision"]} | body,
    )


async def correct(client: AsyncClient, account: Account, entry: Json, **food: Any) -> Json:  # noqa: ANN401
    response = await patch(client, account, entry, entry_body(**food))
    assert response.status_code == 200, response.text
    return response.json()


async def remove(client: AsyncClient, account: Account, entry: Json, **params: Any) -> Response:  # noqa: ANN401
    return await client.delete(
        f"/v1/consumption/{entry['id']}",
        headers=account.headers,
        params={"operation_id": str(uuid4()), "expected_revision": entry["revision"]} | params,
    )


async def entries(client: AsyncClient, account: Account) -> list[Json]:
    period = {
        "start_date": (today() - timedelta(days=20)).isoformat(),
        "end_date": (today() + timedelta(days=1)).isoformat(),
    }
    response = await client.get("/v1/consumption", headers=account.headers, params=period)
    assert response.status_code == 200, response.text
    return response.json()["items"]


def code(response: Response) -> tuple[int, str]:
    return response.status_code, response.json()["error"]["code"]


@pytest.fixture
async def activate(admin: AsyncConnection[DictRow]) -> AsyncIterator[Activate]:
    """Put a set of invented factors in use, and none when the test ends."""

    async def use(values: dict[str, tuple[str, str]]) -> None:
        cursor = await admin.execute("SELECT id FROM science.sources LIMIT 1")
        source = await cursor.fetchone()
        assert source is not None
        cursor = await admin.execute(
            "INSERT INTO science.factor_sets (key, approved_by, approved_on)"
            " VALUES (%s, 'synthetic', '2000-01-01') RETURNING id",
            (f"synthetic-{uuid4().hex}",),
        )
        factor_set = await cursor.fetchone()
        assert factor_set is not None
        for key, (value, basis) in values.items():
            cursor = await admin.execute(
                "INSERT INTO science.factor_versions (factor_key, version, value, unit, activity,"
                " status, geography, reference_year, source_id, source_locator, boundary,"
                " gwp_basis, methodology, limitations, approved_by, approved_on)"
                " SELECT %(key)s::text, coalesce(max(version), 0) + 1, %(value)s, 'kg',"
                " %(activity)s, 'synthetic', 'nowhere', 2000, %(source)s, 'none', 'none',"
                " 'AR6 GWP100', 'none', 'Invented for tests', 'synthetic', '2000-01-01'"
                " FROM science.factor_versions WHERE factor_key = %(key)s RETURNING id",
                {
                    "key": key,
                    "value": value,
                    "activity": f"food_mass_{basis}",
                    "source": source["id"],
                },
            )
            version = await cursor.fetchone()
            assert version is not None
            await admin.execute(
                "INSERT INTO science.factor_set_members VALUES (%s, %s, %s)",
                (factor_set["id"], key, version["id"]),
            )
        await admin.execute(
            "INSERT INTO science.factor_set_activations (factor_set_id) VALUES (%s)",
            (factor_set["id"],),
        )

    yield use
    await admin.execute("INSERT INTO science.factor_set_activations (factor_set_id) VALUES (NULL)")


@pytest.fixture
def synthetic_factors(monkeypatch: pytest.MonkeyPatch, activate: Activate) -> Activate:
    monkeypatch.setattr(science, "FactorSet", partial(FactorSet, allow_synthetic=True))
    return activate


async def test_the_catalog_lists_foods_without_claiming_a_factor(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    response = await client.get("/v1/catalogs/food", headers=(await create_account()).headers)

    groups = response.json()["groups"]
    foods = {food["key"]: food for group in groups for food in group["foods"]}
    assert len(groups) == 11
    assert len(foods) == 57
    assert not any(food["calculable"] for food in foods.values())
    assert foods["beef_steak"]["portion_mass_g"] == 80
    # Only a raw factor is planned for anchovy, so no cooked portion is offered.
    assert foods["anchovy"]["basis"] == "raw"
    assert foods["anchovy"]["portion_mass_g"] is None
    assert foods["bread_white"]["name"] == {"tr": "Beyaz ekmek", "en": "White bread"}


async def test_without_an_approved_factor_the_result_is_unknown_not_zero(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()

    entry = await log(client, account)

    assert entry["result"]["status"] == "uncomputable"
    assert entry["result"]["reason"] == "missing_factor"
    assert entry["result"]["kg_co2e"] is None
    assert entry["food"]["mass_g"] == 200
    assert await entries(client, account) == [entry]


async def test_calculates_grams_and_names_the_source(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    await synthetic_factors({"food.apple": ("0.4", "raw")})

    entry = await log(client, await create_account(), amount=250)

    # By hand: 0.250 kg x 0.4 kg CO2e/kg = 0.1 kg CO2e.
    assert entry["result"]["kg_co2e"] == pytest.approx(0.1, abs=1e-12)
    assert entry["result"]["status"] == "calculated"
    assert entry["result"]["factor"]["geography"] == "nowhere"
    assert entry["result"]["factor"]["limitations"] == "Invented for tests"


async def test_a_portion_must_be_approved_before_it_gives_a_result(
    client: AsyncClient,
    create_account: CreateAccount,
    synthetic_factors: Activate,
    admin: AsyncConnection[DictRow],
) -> None:
    await synthetic_factors({"food.apple": ("0.4", "raw")})
    account = await create_account()

    entry = await log(client, account, amount=2, unit="portion")
    assert entry["food"]["mass_g"] == 300
    assert entry["result"]["reason"] == "unapproved_portion"

    # Rolled back, so the approval does not reach other tests.
    with pytest.raises(RaiseException, match="cannot be changed"):
        async with admin.transaction():
            approve = (
                "UPDATE science.portion_versions SET approved_by = 'synthetic',"
                " approved_on = '2000-01-01', mass_g = mass_g + %s WHERE portion_key = 'fruit'"
            )
            await admin.execute(approve, (0,))
            await admin.execute(approve, (0,))
    with pytest.raises(RaiseException, match="cannot be changed"):
        await admin.execute(approve, (1,))


async def test_an_unspecified_food_has_no_result(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    await synthetic_factors({"food.apple": ("0.4", "raw")})
    entry = await log(client, await create_account(), food_key="vegetables_unspecified")
    assert entry["result"]["reason"] == "unspecified_food"


async def test_a_new_factor_set_completes_unknown_results_and_keeps_known_ones(
    client: AsyncClient,
    create_account: CreateAccount,
    synthetic_factors: Activate,
    admin: AsyncConnection[DictRow],
) -> None:
    account = await create_account()
    await synthetic_factors({"food.apple": ("0.4", "raw")})
    apple = await log(client, account, amount=1000)
    rice = await log(client, account, food_key="rice", amount=1000)
    assert rice["result"]["reason"] == "missing_factor"

    await synthetic_factors({"food.apple": ("9", "raw"), "food.rice": ("3", "cooked")})
    now = {entry["food"]["food_key"]: entry for entry in await entries(client, account)}

    assert now["apple"] == apple
    assert now["rice"]["result"]["kg_co2e"] == 3
    cursor = await admin.execute(
        "SELECT is_current FROM app.calculation_runs WHERE activity_id = %s ORDER BY calculated_at",
        (rice["id"],),
    )
    assert [run["is_current"] for run in await cursor.fetchall()] == [False, True]


async def test_the_application_refuses_synthetic_factors(
    client: AsyncClient, create_account: CreateAccount, activate: Activate
) -> None:
    await activate({"food.apple": ("0.4", "raw")})
    account = await create_account()

    response = await post(client, account, entry_body())

    # The whole request fails, so no entry is stored without a valid result.
    assert code(response) == (500, "INTERNAL_ERROR")
    await activate({})
    assert await entries(client, account) == []


async def test_a_correction_recalculates_and_keeps_the_earlier_entry(
    client: AsyncClient,
    create_account: CreateAccount,
    synthetic_factors: Activate,
    admin: AsyncConnection[DictRow],
) -> None:
    await synthetic_factors({"food.apple": ("0.4", "raw")})
    account = await create_account()
    entry = await log(client, account, amount=250)

    changed = await correct(client, account, entry, amount=500, meal="lunch")

    assert changed["revision"] == 2
    assert changed["food"]["meal"] == "lunch"
    assert changed["result"]["kg_co2e"] == pytest.approx(0.2, abs=1e-12)
    assert await entries(client, account) == [changed]
    cursor = await admin.execute(
        "SELECT revision, previous FROM app.activity_revisions WHERE activity_id = %s",
        (entry["id"],),
    )
    history = await cursor.fetchall()
    assert [(row["revision"], row["previous"]["food"]["amount"]) for row in history] == [(1, 250)]


async def test_a_stale_correction_is_refused(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    entry = await log(client, account)
    await correct(client, account, entry, amount=1)

    stale = await patch(client, account, entry, entry_body(amount=2))

    assert code(stale) == (409, "REVISION_CONFLICT")
    assert stale.json()["error"]["details"] == {"current_revision": 2}
    assert code(await remove(client, account, entry)) == (409, "REVISION_CONFLICT")
    assert (await entries(client, account))[0]["food"]["amount"] == 1


async def test_retries_change_nothing_twice(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    body = {"id": str(uuid4())} | entry_body()
    first, retry = [await post(client, account, body) for _ in range(2)]
    assert (first.status_code, retry.status_code) == (201, 201)
    assert first.json() == retry.json()

    changed = body | {"food": body["food"] | {"amount": 1}}
    assert code(await post(client, account, changed)) == (409, "IDEMPOTENCY_CONFLICT")
    same_id = changed | {"operation_id": str(uuid4())}
    assert code(await post(client, account, same_id)) == (409, "IDEMPOTENCY_CONFLICT")

    update = entry_body(amount=3)
    results = [await patch(client, account, first.json(), update) for _ in range(2)]
    assert [r.json()["revision"] for r in results] == [2, 2]

    operation = {"operation_id": str(uuid4())}
    for _ in range(2):
        response = await remove(client, account, results[0].json(), **operation)
        assert response.status_code == 204
    assert await entries(client, account) == []
    # A late retry of the creation does not bring the entry back.
    assert code(await post(client, account, body)) == (404, "NOT_FOUND")


async def test_a_whole_day_total_and_a_meal_are_not_counted_together(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    lunch = await log(client, account, meal="lunch")
    dinner = await log(client, account, meal="dinner")
    await log(client, account, food_key="rice", meal="whole_day")

    total = await post(client, account, entry_body(meal="whole_day"))
    assert code(total) == (409, "DUPLICATE_CONSUMPTION")
    assert total.json()["error"]["details"] == {"existing_activity_id": lunch["id"]}
    second = await post(client, account, entry_body(food_key="rice", meal="whole_day"))
    assert code(second) == (409, "DUPLICATE_CONSUMPTION")
    # Turning one of two meals into the total would count the other one twice.
    changed = await patch(client, account, dinner, entry_body(meal="whole_day"))
    assert code(changed) == (409, "DUPLICATE_CONSUMPTION")
    yesterday = entry_body(today() - timedelta(days=1), meal="whole_day")
    assert (await post(client, account, yesterday)).status_code == 201


async def test_only_the_last_seven_days_can_change_but_all_can_be_deleted(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    # Two days of distance, so a test run at midnight UTC stays correct.
    old, future = today() - timedelta(days=9), today() + timedelta(days=2)
    assert code(await post(client, account, entry_body(old))) == (409, "EDIT_WINDOW_CLOSED")
    refused = await post(client, account, entry_body(future))
    assert refused.json()["error"]["details"]["fields"][0]["code"] == "future_date"

    entry = await log(client, account)
    assert code(await patch(client, account, entry, entry_body(old))) == (409, "EDIT_WINDOW_CLOSED")
    await admin.execute(
        "UPDATE app.activities SET local_date = %s WHERE id = %s", (old, entry["id"])
    )
    assert code(await patch(client, account, entry, entry_body())) == (409, "EDIT_WINDOW_CLOSED")
    assert (await remove(client, account, entry)).status_code == 204


@pytest.mark.parametrize(
    ("food", "expected"),
    [
        ({"food_key": "unicorn"}, "unknown_food"),
        ({"food_key": "anchovy", "unit": "portion", "amount": 1}, "no_portion"),
        ({"unit": "portion", "amount": 51}, "too_large"),
    ],
)
async def test_refuses_impossible_entries(
    client: AsyncClient, create_account: CreateAccount, food: Json, expected: str
) -> None:
    account = await create_account()
    response = await post(client, account, entry_body(**food))
    assert response.status_code == 422
    assert response.json()["error"]["details"]["fields"][0]["code"] == expected
    assert await entries(client, account) == []


@pytest.mark.parametrize("days", [-1, 0, 32])
async def test_the_period_is_bounded(
    client: AsyncClient, create_account: CreateAccount, days: int
) -> None:
    params = {
        "start_date": today().isoformat(),
        "end_date": (today() + timedelta(days=days)).isoformat(),
    }
    response = await client.get(
        "/v1/consumption", headers=(await create_account()).headers, params=params
    )
    assert response.status_code == 422


async def test_users_cannot_reach_each_others_entries(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    alice, bob = await create_account(), await create_account()
    entry = await log(client, alice)

    assert await entries(client, bob) == []
    assert code(await patch(client, bob, entry, entry_body(amount=1))) == (404, "NOT_FOUND")
    assert code(await remove(client, bob, entry)) == (404, "NOT_FOUND")
    taken = entry_body() | {"id": entry["id"]}
    assert code(await post(client, bob, taken)) == (409, "IDEMPOTENCY_CONFLICT")
    assert await entries(client, alice) == [entry]


async def test_the_api_cannot_change_reference_data(
    settings: Settings, create_account: CreateAccount
) -> None:
    verifier = TokenVerifier(settings.auth_issuer)
    principal = await verifier.verify((await create_account()).token)
    await verifier.close()
    database = Database(settings.database_url.get_secret_value(), max_connections=1)
    await database.open()
    try:
        for statement in (
            "UPDATE science.foods SET name_en = 'x'",
            "INSERT INTO science.factor_set_activations (factor_set_id) VALUES (NULL)",
            "DELETE FROM science.portion_versions",
        ):
            with pytest.raises(InsufficientPrivilege):
                async with database.user_transaction(principal) as connection:
                    await connection.execute(statement)
    finally:
        await database.close()


async def test_stored_factors_cannot_change_and_results_are_never_ambiguous(
    client: AsyncClient,
    create_account: CreateAccount,
    activate: Activate,
    admin: AsyncConnection[DictRow],
) -> None:
    entry = await log(client, await create_account())
    await activate({"food.apple": ("0.4", "raw")})
    with pytest.raises(RaiseException, match="cannot be changed"):
        await admin.execute("UPDATE science.factor_versions SET value = 1")
    # Neither a result nor a reason would look like zero emissions.
    with pytest.raises(CheckViolation):
        await admin.execute(
            "UPDATE app.emission_components SET uncomputable = NULL WHERE run_id IN"
            " (SELECT id FROM app.calculation_runs WHERE activity_id = %s)",
            (entry["id"],),
        )
