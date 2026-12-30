"""Flights and the comparison against the real database (P1-03b).

Factors here are invented and only usable through the `synthetic_factors` fixture.
"""

import pytest
from httpx import AsyncClient
from psycopg import AsyncConnection
from psycopg.errors import CheckViolation
from psycopg.rows import DictRow

from tests.database.conftest import Account, Activate, CreateAccount
from tests.database.test_consumption import Json, code, entries, patch
from tests.database.test_footprint import footprints
from tests.database.test_transport import log_trip, post_trip, trip_body

pytestmark = pytest.mark.anyio

PER_PASSENGER = ("passenger_distance", "passenger-km")
FACTORS = {
    "transport.flight_domestic_economy": ("0.2", *PER_PASSENGER),
    "transport.flight_international_economy": ("0.1", *PER_PASSENGER),
    "transport.flight_international_business": ("0.3", *PER_PASSENGER),
    "transport.bus": ("0.1", *PER_PASSENGER),
    "transport.petrol": ("3", "car_fuel", "L"),
}


def flight(origin: str = "IST", destination: str = "ESB", cabin: str = "economy") -> Json:
    return {
        "mode": "plane",
        "distance_km": None,
        "flight": {"origin": origin, "destination": destination, "cabin": cabin},
    }


async def search(client: AsyncClient, account: Account, query: str) -> list[Json]:
    response = await client.get(
        "/v1/catalogs/airports", headers=account.headers, params={"query": query}
    )
    assert response.status_code == 200, response.text
    return response.json()["items"]


async def test_airports_are_found_by_code_name_city_and_region(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    account = await create_account()
    for query, expected in (
        ("ist", "IST"),
        ("sabiha gökçen", "SAW"),
        ("GOKCEN sabiha", "SAW"),
        ("izmir", "ADB"),
        ("İzmir", "ADB"),
        ("adana", "COV"),
        ("heathrow", "LHR"),
        ("esb", "ESB"),
    ):
        assert (await search(client, account, query))[0]["iata"] == expected, query
    assert (await search(client, account, "adb"))[0] == {
        "iata": "ADB",
        "name": "Adnan Menderes International Airport",
        "city": "Gaziemir",
        "region": "İzmir",
        "country_code": "TR",
    }
    assert len(await search(client, account, "international")) == 20
    # Wildcards and quotes are not search words.
    for query in ("%%", "__", "';--", "zzzzzz"):
        assert await search(client, account, query) == []
    short = await client.get(
        "/v1/catalogs/airports", headers=account.headers, params={"query": "a"}
    )
    assert short.status_code == 422


async def test_the_catalog_names_cabins_and_comparable_modes(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    response = await client.get("/v1/catalogs/transport", headers=(await create_account()).headers)
    catalog = response.json()
    assert [(c["key"], c["domestic"]) for c in catalog["cabins"]] == [
        ("economy", True),
        ("premium_economy", False),
        ("business", True),
        ("first", False),
    ]
    assert {m["key"] for m in catalog["modes"] if m["comparable"]} == {
        "car",
        "motorcycle",
        "taxi",
        "bus",
    }


async def test_a_flight_is_calculated_from_its_airports(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    await synthetic_factors(FACTORS)
    account = await create_account()

    home = await log_trip(client, account, **flight())
    km = home["transport"]["distance_km"]
    # Published great-circle distances: about 380, 2490 and 8030 km.
    assert km == pytest.approx(380, abs=5)
    assert home["result"]["kg_co2e"] == pytest.approx(km * 0.2)
    assert home["result"]["factor"]["key"] == "transport.flight_domestic_economy"
    assert home["transport"]["flight"]["origin"]["iata"] == "IST"
    assert home["comparison"] is None

    abroad = await log_trip(client, account, **flight(destination="LHR", cabin="business"))
    km = abroad["transport"]["distance_km"]
    assert km == pytest.approx(2490, abs=20)
    assert abroad["result"]["kg_co2e"] == pytest.approx(km * 0.3)

    # Correcting the route calculates the distance again.
    changed = await patch(client, account, home, trip_body(**flight(destination="JFK")))
    assert changed.status_code == 200, changed.text
    assert changed.json()["transport"]["distance_km"] == pytest.approx(8030, abs=40)
    assert changed.json()["result"]["factor"]["key"] == "transport.flight_international_economy"


@pytest.mark.parametrize(
    ("transport", "path", "expected"),
    [
        ({"mode": "plane", "distance_km": None}, ["flight"], "missing"),
        (flight() | {"distance_km": 400}, ["distance_km"], "not_applicable"),
        (flight() | {"occupants": 1}, ["occupants"], "not_applicable"),
        (flight(origin="XXX"), ["flight", "origin"], "unknown_airport"),
        (flight(destination="XXX"), ["flight", "destination"], "unknown_airport"),
        (flight(destination="IST"), ["flight", "destination"], "same_airport"),
        (flight(cabin="cockpit"), ["flight", "cabin"], "unknown_cabin"),
        (flight(cabin="first"), ["flight", "cabin"], "not_applicable"),
        (flight() | {"instead_of": {"mode": "bus"}}, ["instead_of"], "not_applicable"),
        ({"flight": flight()["flight"]}, ["flight"], "not_applicable"),
        ({"distance_km": None}, ["distance_km"], "missing"),
        ({"instead_of": {"mode": "taxi"}}, ["instead_of"], "not_applicable"),
        (
            {"mode": "walking", "instead_of": {"mode": "train"}},
            ["instead_of", "mode"],
            "unknown_mode",
        ),
        ({"mode": "walking", "instead_of": {"mode": "car"}}, ["instead_of", "fuel"], "missing"),
        (
            {"mode": "walking", "instead_of": {"mode": "bus", "fuel": "petrol"}},
            ["instead_of", "fuel"],
            "not_applicable",
        ),
        (
            {
                "mode": "walking",
                "instead_of": {"mode": "car", "fuel": "petrol", "consumption": 0.5},
            },
            ["instead_of", "consumption"],
            "out_of_range",
        ),
    ],
)
async def test_refuses_what_does_not_fit(
    client: AsyncClient,
    create_account: CreateAccount,
    transport: Json,
    path: list[str],
    expected: str,
) -> None:
    account = await create_account()
    response = await post_trip(client, account, trip_body(**transport))
    assert response.status_code == 422, response.text
    assert response.json()["error"]["details"]["fields"] == [
        {"path": ["body", "transport", *path], "code": expected}
    ]
    assert await entries(client, account) == []


async def test_a_comparison_never_touches_the_footprint(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    await synthetic_factors(FACTORS)
    account = await create_account()

    # 10 passenger-km x 0.1 = 1 kg by bus.
    walk = await log_trip(client, account, mode="walking", instead_of={"mode": "bus"})
    assert walk["result"]["kg_co2e"] == 0
    assert walk["comparison"]["kg_co2e"] == pytest.approx(1)
    assert walk["comparison"]["factor"]["key"] == "transport.bus"
    assert walk["transport"]["instead_of"] == {"mode": "bus", "fuel": None, "consumption": None}

    # Alone in the car: 10 km x 6 L/100 km x 3 = 1.8 kg.
    car = {"mode": "car", "fuel": "petrol", "consumption": 6}
    ride = await log_trip(client, account, mode="cycling", instead_of=car)
    assert ride["comparison"]["kg_co2e"] == pytest.approx(1.8)

    [day] = await footprints(client, account)
    assert (day["status"], day["kg_co2e"]) == ("calculated", 0)
    assert day["sources"] == []

    # It can be removed again, and the walk stays what it was.
    plain = await patch(client, account, walk, trip_body(mode="walking"))
    assert plain.json()["comparison"] is None
    assert plain.json()["result"]["kg_co2e"] == 0


async def test_a_comparison_without_a_factor_waits_and_is_then_completed(
    client: AsyncClient, create_account: CreateAccount, synthetic_factors: Activate
) -> None:
    account = await create_account()
    await log_trip(client, account, mode="walking", instead_of={"mode": "bus"})
    unknown = {"mode": "car", "fuel": "electric", "consumption": 16}
    await log_trip(client, account, mode="walking", instead_of=unknown)
    electric, bus = await entries(client, account)
    assert (bus["comparison"]["kg_co2e"], bus["comparison"]["reason"]) == (None, "missing_factor")
    assert electric["comparison"]["reason"] == "missing_charging_efficiency"
    # The walk itself is known, so the day is complete.
    assert (await footprints(client, account))[0]["status"] == "calculated"

    await synthetic_factors(FACTORS)
    electric, bus = await entries(client, account)
    assert bus["comparison"]["kg_co2e"] == pytest.approx(1)
    assert electric["comparison"]["kg_co2e"] is None


async def test_the_database_refuses_inconsistent_details(
    client: AsyncClient, create_account: CreateAccount, admin: AsyncConnection[DictRow]
) -> None:
    account = await create_account()
    plane = await log_trip(client, account, **flight())
    walk = await log_trip(client, account, mode="walking", instead_of={"mode": "bus"})

    async def refuse(change: str, entry: Json) -> None:
        with pytest.raises(CheckViolation):
            await admin.execute(
                f"UPDATE app.transport_details SET {change} WHERE activity_id = %s",  # type: ignore[arg-type]  # noqa: S608 - fixed text below
                (entry["id"],),
            )

    for change in (
        "cabin = NULL",
        "origin = NULL",
        "destination = origin",
        "mode = 'bus'",
        "alternative = 'bus'",
    ):
        await refuse(change, plane)
    for change in ("mode = 'bus'", "alternative = 'car'", "alternative_consumption = 5"):
        await refuse(change, walk)


async def test_other_accounts_stay_apart(
    client: AsyncClient, create_account: CreateAccount
) -> None:
    alice, bob = await create_account(), await create_account()
    walk = await log_trip(client, alice, mode="walking", instead_of={"mode": "bus"})
    assert await entries(client, bob) == []
    assert code(await patch(client, bob, walk, trip_body(mode="walking"))) == (404, "NOT_FOUND")
