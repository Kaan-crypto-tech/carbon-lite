"""Food formulas (MET-007), with invented factors."""

from decimal import Decimal
from fractions import Fraction

import pytest

from app.modules.carbon.calculation import Provenance, calculate
from app.modules.carbon.food import food_component, food_mass
from app.modules.carbon.units import IncompatibleUnitsError, Quantity, Unit
from tests.science.synthetic import factor, synthetic_set

COOKED = synthetic_set(factor(key="food", activity="food_mass_cooked", value=Decimal("2")))


def test_portions_and_grams_give_the_same_mass() -> None:
    # By hand: 1.5 portions x 80 g = 120 g.
    portions = food_mass(Decimal("1.5"), Unit.ITEM, Decimal(80))
    assert portions == Quantity(Fraction(120), Unit.GRAM)
    assert food_mass(120, Unit.GRAM) == portions


def test_portions_need_a_portion_mass() -> None:
    with pytest.raises(ValueError, match="no standard portion"):
        food_mass(1, Unit.ITEM)


def test_volume_is_not_a_mass() -> None:
    with pytest.raises(IncompatibleUnitsError):
        food_mass(1, Unit.LITRE)


def _component(basis: str) -> Fraction | None:
    component = food_component(
        key="food:1",
        factor_key="food",
        basis=basis,
        mass=food_mass(250, Unit.GRAM),
        provenance=Provenance.APPROXIMATE,
    )
    return calculate(component, COOKED).kg_co2e


def test_mass_times_factor() -> None:
    # By hand: 0.250 kg x 2 kg CO2e/kg = 0.5 kg CO2e.
    assert _component("cooked") == Fraction(1, 2)


def test_a_cooked_factor_is_refused_for_a_raw_mass() -> None:
    with pytest.raises(ValueError, match="food_mass_cooked"):
        _component("raw")
