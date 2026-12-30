"""Trip logging against the real database (REQ-TRANS-002 to 005, MET-011 to 015).

Factors here are invented and only usable through the `synthetic_factors` fixture.
"""

from typing import Any
from uuid import uuid4

import pytest
from httpx import AsyncClient, Response
from psycopg import AsyncConnection
from psycopg.errors import CheckViolation
from psycopg.rows import DictRow

from tests.database.conftest import Account, Activate, CreateAccount
from tests.database.test_consumption import Json, code, entries, entry_body, patch

pytestmark = pytest.mark.anyio

FACTORS = {
    "transport.petrol": ("3", "car_fuel", "L"),
    "transport.bus": ("0.1", "passenger_distance", "passenger-km"),
    "transport.motorcycle": ("0.2", "vehicle_distance", "km"),
}


def trip_body(**transport: Any) -> Json:  # noqa: ANN401
    body = entry_body()
    del body["food"]
    return body | {"transport": {"mode": "bus", "distance_km": 10} | transport}


async def post_trip(client: AsyncClient, account: Account, body: Json) -> Response:
    return await client.post(
        "/v1/consumption",
        headers=account.headers,
        json={"id": str(uuid4()), "category": "transport"} | body,
    )


async def log_trip(client: AsyncClient, account: Account, **transport: Any) -> Json:  # noqa: ANN401
    response = await post_trip(client, account, trip_body(**transport))
    assert response.status_code == 201, response.text
    return response.json()


CAR = {"mode": "car", "distance_km": 100, "fuel": "petrol", "consumption": 6, "occupants": 2}


async def test_the_catalog_lists_modes_and_fuels(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    response = await client.get("/v1/catalogs/transport", headers=(await create_account()).headers)

    modes = {mode["key"]: mode for mode in response.json()["modes"]}
    assert list(modes)[:3] == ["car", "motorcycle", "taxi"]
    assert len(modes) == 12
    assert [fuel["key"] for fuel in modes["car"]["fuels"]] == [
        "petrol",
        "diesel",
        "lpg",
        "hybrid",
        "electric",
    ]
    assert modes["car"]["max_occupants"] == 9
    assert modes["bus"]["fuels"] is None
    # Without factors only walking and cycling give a result.
    assert {key for key, mode in modes.items() if mode["calculable"]} == {"walking", "cycling"}


async def test_calculates_each_formula_by_hand(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    await synthetic_factors(FACTORS)
    account = await create_account()

    # 100 km x 6 L/100 km x 3 kg CO2e/L / 2 people = 9 kg CO2e.
    car = await log_trip(client, account, **CAR)
    # A hybrid uses the petrol factor: 50 x 4 / 100 x 3 / 1 = 6.
    hybrid = await log_trip(
        client,
        account,
        **CAR | {"fuel": "hybrid", "distance_km": 50, "consumption": 4, "occupants": 1},
    )
    # 10 passenger-km x 0.1 = 1, never divided by a passenger count.
    bus = await log_trip(client, account)
    # 30 km x 0.2 / 2 riders = 3.
    motorcycle = await log_trip(client, account, mode="motorcycle", distance_km=30, occupants=2)
    alone = await log_trip(client, account, mode="motorcycle", distance_km=30)

    assert car["result"]["kg_co2e"] == pytest.approx(9)
    assert hybrid["result"]["kg_co2e"] == pytest.approx(6)
    assert bus["result"]["kg_co2e"] == pytest.approx(1)
    assert motorcycle["result"]["kg_co2e"] == pytest.approx(3)
    assert alone["transport"]["occupants"] == 1
    assert alone["result"]["kg_co2e"] == pytest.approx(6)
    assert car["result"]["factor"]["key"] == "transport.petrol"
    assert hybrid["result"]["factor"]["key"] == "transport.petrol"


async def test_walking_is_zero_by_method_and_unsupported_modes_are_unknown(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()

    walk = await log_trip(client, account, mode="walking", distance_km=2.5)
    metro = await log_trip(client, account, mode="metro_tram")
    dolmus = await log_trip(client, account, mode="minibus")
    electric = await log_trip(client, account, **CAR | {"fuel": "electric", "consumption": 16})
    unknown = await log_trip(client, account, **CAR | {"consumption": None})

    assert walk["result"] | {"calculated_at": None} == {
        "status": "calculated",
        "method": "no_operational_emissions",
        "kg_co2e": 0,
        "reason": None,
        "factor": None,
        "method_version": 1,
        "calculated_at": None,
    }
    assert metro["result"]["reason"] == dolmus["result"]["reason"] == "unsupported_mode"
    assert electric["result"]["reason"] == "missing_charging_efficiency"
    assert unknown["result"]["reason"] == "missing_fuel_consumption"
    assert unknown["transport"]["consumption"] is None
    for entry in (metro, dolmus, electric, unknown):
        assert entry["result"]["kg_co2e"] is None


@pytest.mark.parametrize(
    ("transport", "field", "expected"),
    [
        ({"mode": "rocket"}, "mode", "unknown_mode"),
        ({"mode": "car", "occupants": 1}, "fuel", "missing"),
        ({"mode": "car", "fuel": "petrol"}, "occupants", "missing"),
        ({"mode": "car", "fuel": "coal", "occupants": 1}, "fuel", "unknown_fuel"),
        (
            {"mode": "car", "fuel": "petrol", "occupants": 1, "consumption": 50},
            "consumption",
            "out_of_range",
        ),
        (
            {"mode": "car", "fuel": "electric", "occupants": 1, "consumption": 2},
            "consumption",
            "out_of_range",
        ),
        ({"mode": "motorcycle", "occupants": 3}, "occupants", "out_of_range"),
        ({"mode": "motorcycle", "fuel": "petrol"}, "fuel", "not_applicable"),
        ({"mode": "bus", "occupants": 2}, "occupants", "not_applicable"),
        ({"mode": "walking", "consumption": 5}, "consumption", "not_applicable"),
    ],
)
async def test_refuses_fields_that_do_not_fit_the_mode(
    client: AsyncClient,
    create_account: CreateAccount,
    transport: Json,
    field: str,
    expected: str,
) -> None:
    account = await create_account()
    response = await post_trip(client, account, trip_body(**transport))
    assert response.status_code == 422, response.text
    assert response.json()["error"]["details"]["fields"] == [
        {"path": ["body", "transport", field], "code": expected}
    ]
    assert await entries(client, account) == []


async def test_a_correction_recalculates_and_cannot_change_the_category(
    client: AsyncClient,
    create_account: CreateAccount,
    synthetic_factors: Activate,
    admin: AsyncConnection[DictRow],
) -> None:
    await synthetic_factors(FACTORS)
    account = await create_account()
    trip = await log_trip(client, account, **CAR)

    changed = await patch(client, account, trip, trip_body(**CAR | {"occupants": 3}))
    assert changed.status_code == 200, changed.text
    assert changed.json()["result"]["kg_co2e"] == pytest.approx(6)

    as_food = await patch(client, account, changed.json(), entry_body())
    assert as_food.status_code == 422
    assert as_food.json()["error"]["details"]["fields"][0]["code"] == "category_mismatch"
    cursor = await admin.execute(
        "SELECT previous FROM app.activity_revisions WHERE activity_id = %s", (trip["id"],)
    )
    previous = (await cursor.fetchone() or {})["previous"]
    assert previous["transport"]["occupants"] == 2
    assert "food" not in previous


async def test_trips_and_food_share_the_day(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    trip = await log_trip(client, account)
    meal = await client.post(
        "/v1/consumption",
        headers=account.headers,
        json={"id": str(uuid4()), "category": "food"} | entry_body(),
    )
    listed = await entries(client, account)

    assert {entry["category"] for entry in listed} == {"food", "transport"}
    assert next(e for e in listed if e["id"] == trip["id"])["food"] is None
    assert next(e for e in listed if e["id"] == meal.json()["id"])["transport"] is None


async def test_the_database_refuses_inconsistent_trips(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    trip = await log_trip(client, await create_account(), **CAR)
    for statement in (
        "UPDATE app.transport_details SET fuel = NULL WHERE activity_id = %s",
        "UPDATE app.transport_details SET mode = 'bus' WHERE activity_id = %s",
        "UPDATE app.transport_details SET distance_km = 0 WHERE activity_id = %s",
        # A zero by method must not carry a factor or a reason.
        "UPDATE app.emission_components SET method = 'no_operational_emissions'"
        " WHERE run_id IN (SELECT id FROM app.calculation_runs WHERE activity_id = %s)",
    ):
        with pytest.raises(CheckViolation):
            await admin.execute(statement, (trip["id"],))
    assert code(
        await post_trip(client, await create_account(), {"id": trip["id"]} | trip_body())
    ) == (
        409,
        "IDEMPOTENCY_CONFLICT",
    )
