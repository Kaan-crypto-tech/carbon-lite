"""Transport formulas (MET-012, MET-013), checked by hand with invented factors."""

from decimal import Decimal
from fractions import Fraction

import pytest

from app.modules.carbon.calculation import Provenance, calculate
from app.modules.carbon.transport import (
    car_component,
    fuel_used,
    passenger_component,
    vehicle_component,
)
from app.modules.carbon.units import Quantity, Unit
from tests.science.synthetic import factor, synthetic_set

FACTORS = synthetic_set(
    factor(key="fuel", activity="car_fuel", value=Decimal(3), per=Unit.LITRE),
    factor(
        key="bus", activity="passenger_distance", value=Decimal("0.1"), per=Unit.PASSENGER_KILOMETRE
    ),
    factor(key="bike", activity="vehicle_distance", value=Decimal("0.2"), per=Unit.KILOMETRE),
)
REPORTED = Provenance.USER_REPORTED


def test_fuel_from_distance_and_consumption() -> None:
    # By hand: 100 km x 6 L/100 km / 100 = 6 L.
    assert fuel_used(100, 6) == Quantity(Fraction(6), Unit.LITRE)
    assert fuel_used(Decimal("12.5"), Decimal("6.4")) == Quantity(Fraction(4, 5), Unit.LITRE)


def test_the_car_is_shared_by_its_occupants() -> None:
    # METHODOLOGY.md section 13: 100 km, 6 L/100 km, 3 kg CO2e/L, 2 people = 9 kg each.
    component = car_component(
        key="trip",
        factor_key="fuel",
        distance_km=100,
        litres_per_100_km=6,
        occupants=2,
        provenance=REPORTED,
    )
    assert calculate(component, FACTORS).kg_co2e == 9


def test_a_passenger_km_factor_is_not_divided_again() -> None:
    # 10 passenger-km x 0.1 = 1 kg CO2e, however full the bus was.
    component = passenger_component(
        key="trip", factor_key="bus", distance_km=10, provenance=REPORTED
    )
    assert calculate(component, FACTORS).kg_co2e == 1


def test_a_motorcycle_is_shared_by_its_riders() -> None:
    # 30 km x 0.2 kg CO2e/km / 2 riders = 3 kg CO2e each.
    component = vehicle_component(
        key="trip", factor_key="bike", distance_km=30, riders=2, provenance=REPORTED
    )
    assert calculate(component, FACTORS).kg_co2e == 3


@pytest.mark.parametrize("people", [0, -1, True])
def test_the_number_of_people_must_be_positive(people: int) -> None:
    with pytest.raises(ValueError, match="positive"):
        car_component(
            key="trip",
            factor_key="fuel",
            distance_km=1,
            litres_per_100_km=6,
            occupants=people,
            provenance=REPORTED,
        )


def test_a_fuel_factor_is_refused_for_a_distance() -> None:
    component = passenger_component(
        key="trip", factor_key="fuel", distance_km=1, provenance=REPORTED
    )
    with pytest.raises(ValueError, match="car_fuel"):
        calculate(component, FACTORS)
