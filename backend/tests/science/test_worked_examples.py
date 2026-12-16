"""The worked examples of METHODOLOGY.md, section 13 (REQ-SCI-009, MET-005)."""

import json
from decimal import Decimal
from fractions import Fraction
from pathlib import Path
from typing import Any

import pytest

from app.modules.carbon.calculation import (
    Component,
    Provenance,
    Uncomputable,
    calculate,
    share_of,
    total,
)
from app.modules.carbon.units import Conversion, Quantity, Unit
from tests.science.synthetic import factor, synthetic_set

_FILE = Path(__file__).parent / "fixtures" / "worked_examples.json"
EXAMPLES: list[dict[str, Any]] = json.loads(_FILE.read_text(encoding="utf-8"))["examples"]


def _quantity(data: dict[str, str]) -> Quantity:
    return Quantity(Decimal(data["amount"]), Unit(data["unit"]))


def _component(key: str = "meal-1", **changes: Any) -> Component:  # noqa: ANN401
    values: dict[str, Any] = {
        "activity": "synthetic-activity",
        "factor_key": "synthetic",
        "quantity": Quantity(1, Unit.KILOGRAM),
        "provenance": Provenance.USER_REPORTED,
    }
    return Component(key=key, **(values | changes))


@pytest.mark.parametrize("example", EXAMPLES, ids=lambda e: e["id"])
def test_arithmetic_example(example: dict[str, Any]) -> None:
    quantity = _quantity(example["quantity"])
    if conversion := example["conversion"]:
        rate = Conversion(_quantity(conversion["result"]), _quantity(conversion["per"]))
        quantity = rate.apply(quantity)
    share = share_of(*map(Decimal, example["share"])) if example["share"] else Fraction(1)
    factors = synthetic_set(
        factor(value=Decimal(example["factor"]["value"]), per=Unit(example["factor"]["per"]))
    )

    result = calculate(_component(quantity=quantity, share=share), factors)

    assert result.kg_co2e is not None
    difference = abs(result.kg_co2e - Fraction(example["expected_kg_co2e"]))
    assert difference <= Fraction(example["tolerance"])


def test_every_arithmetic_example_of_the_methodology_is_present() -> None:
    assert len(EXAMPLES) == 10
    assert len({example["id"] for example in EXAMPLES}) == 10


def test_duplicate_component_counts_once() -> None:
    factors = synthetic_set(factor())
    in_food = calculate(_component("oven-use"), factors)
    in_energy = calculate(_component("oven-use"), factors)

    assert total([in_food, in_energy]).kg_co2e == 2


def test_missing_factor_is_uncomputable_not_zero() -> None:
    result = calculate(_component(factor_key="unknown"), synthetic_set(factor()))

    assert result.kg_co2e is None
    assert result.uncomputable is Uncomputable.MISSING_FACTOR


def test_recalculation_with_a_new_factor_version_is_distinguishable() -> None:
    component = _component()
    original = calculate(component, synthetic_set(factor(), set_id="set-1"))
    updated = synthetic_set(factor(version=2, value=3), set_id="set-2")
    recalculated = calculate(component, updated)

    assert (original.factor_set_id, original.factor_version, original.kg_co2e) == ("set-1", 1, 2)
    assert (recalculated.factor_set_id, recalculated.factor_version) == ("set-2", 2)
    assert recalculated.kg_co2e == 3
    assert original.component == recalculated.component


def test_missing_quantity_differs_from_a_true_zero() -> None:
    factors = synthetic_set(factor())
    missing = calculate(_component("a", quantity=None, provenance=None), factors)
    zero = calculate(_component("b", quantity=Quantity(0, Unit.KILOGRAM)), factors)

    assert (missing.kg_co2e, missing.uncomputable) == (None, Uncomputable.MISSING_QUANTITY)
    assert (zero.kg_co2e, zero.uncomputable) == (0, None)


def test_total_reports_what_is_missing() -> None:
    factors = synthetic_set(factor())
    known = calculate(_component("a"), factors)
    missing = calculate(_component("b", quantity=None, provenance=None), factors)

    partial = total([known, missing])
    assert (partial.kg_co2e, partial.complete) == (2, False)
    assert partial.uncomputable_keys == ("b",)
    assert total([known]).complete
    # Nothing computable is unknown, not zero.
    assert total([missing]).kg_co2e is None
    assert total([]).kg_co2e is None
    assert not total([]).complete


def test_conflicting_results_for_one_component_are_rejected() -> None:
    factors = synthetic_set(factor())
    one = calculate(_component("a"), factors)
    other = calculate(_component("a", quantity=Quantity(2, Unit.KILOGRAM)), factors)

    with pytest.raises(ValueError, match="Conflicting results for component a"):
        total([one, other])


def test_equal_shares_add_up_to_the_whole() -> None:
    """A third has no finite decimal, so rounding would lose part of it."""
    factors = synthetic_set(factor())
    parts = [calculate(_component(f"p{i}", share=share_of(1, 3)), factors) for i in range(3)]

    assert total(parts).kg_co2e == 2
