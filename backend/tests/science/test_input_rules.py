"""Invalid input and unapproved factors are refused (MET-044, REQ-SCI-005, 006)."""

import ast
from decimal import Decimal
from fractions import Fraction
from pathlib import Path
from typing import Any

import pytest

import app
from app.modules.carbon.calculation import Component, Provenance, calculate, share_of
from app.modules.carbon.factors import FactorSet, FactorStatus, GwpBasis, UnapprovedFactorError
from app.modules.carbon.units import Conversion, IncompatibleUnitsError, Quantity, Unit
from tests.science.synthetic import factor, reviewed, synthetic_set


@pytest.mark.parametrize("amount", [Decimal("NaN"), Decimal("Infinity"), Decimal(-1), -1])
def test_rejects_invalid_numbers(amount: Decimal | int) -> None:
    with pytest.raises(ValueError, match="amount must"):
        Quantity(amount, Unit.KILOGRAM)


@pytest.mark.parametrize("amount", [0.1, True, "1", None])
def test_rejects_inexact_or_untyped_numbers(amount: Any) -> None:  # noqa: ANN401
    with pytest.raises(TypeError):
        Quantity(amount, Unit.KILOGRAM)


@pytest.mark.parametrize(
    ("unit", "target"),
    [
        (Unit.LITRE, Unit.KILOGRAM),
        (Unit.KILOMETRE, Unit.PASSENGER_KILOMETRE),
        (Unit.HOUR, Unit.KILOWATT_HOUR),
        (Unit.ITEM, Unit.KILOGRAM),
    ],
)
def test_rejects_units_of_different_dimensions(unit: Unit, target: Unit) -> None:
    with pytest.raises(IncompatibleUnitsError):
        Quantity(1, unit).to(target)


@pytest.mark.parametrize(
    ("amount", "unit", "expected", "target"),
    [
        (1, Unit.KILOGRAM, 1000, Unit.GRAM),
        (1, Unit.CUBIC_METRE, 1_000_000, Unit.MILLILITRE),
        (1, Unit.DAY, 1440, Unit.MINUTE),
        (250, Unit.METRE, Fraction(1, 4), Unit.KILOMETRE),
        (1, Unit.WATT_HOUR, Fraction(1, 1000), Unit.KILOWATT_HOUR),
    ],
)
def test_converts_units_exactly(
    amount: int, unit: Unit, expected: int | Fraction, target: Unit
) -> None:
    assert Quantity(amount, unit).to(target) == Quantity(expected, target)


def test_rejects_zero_occupancy_lifetime_and_rate() -> None:
    with pytest.raises(ValueError, match="whole must not be zero"):
        share_of(1, 0)
    with pytest.raises(ValueError, match="per zero"):
        Conversion(Quantity(6, Unit.LITRE), Quantity(0, Unit.KILOMETRE))


def _component(**changes: Any) -> Component:  # noqa: ANN401
    values: dict[str, Any] = {
        "key": "a",
        "activity": "synthetic-activity",
        "factor_key": "synthetic",
        "quantity": Quantity(1, Unit.KILOGRAM),
        "provenance": Provenance.MEASURED,
    }
    return Component(**(values | changes))


def test_rejects_a_share_above_the_whole() -> None:
    with pytest.raises(ValueError, match="share"):
        _component(share=share_of(3, 2))


def test_a_quantity_always_has_a_provenance() -> None:
    with pytest.raises(ValueError, match="provenance"):
        _component(provenance=None)
    with pytest.raises(ValueError, match="provenance"):
        _component(quantity=None)


def test_rejects_a_factor_of_another_activity_or_dimension() -> None:
    """Raw and cooked food share a unit, so the activity must match too."""
    raw = synthetic_set(factor(activity="raw"))
    with pytest.raises(ValueError, match="is for raw, not cooked"):
        calculate(_component(activity="cooked"), raw)
    with pytest.raises(IncompatibleUnitsError):
        calculate(_component(), synthetic_set(factor(per=Unit.LITRE)))


def test_only_approved_factors_enter_a_normal_set() -> None:
    for status in (FactorStatus.DRAFT, FactorStatus.SYNTHETIC):
        with pytest.raises(UnapprovedFactorError):
            FactorSet("release", [reviewed(status=status)])
    # Archived versions stay usable to reproduce earlier results.
    for status in (FactorStatus.APPROVED, FactorStatus.ARCHIVED):
        assert FactorSet("release", [reviewed(status=status)]).get("synthetic") is not None


def test_a_test_set_cannot_mix_in_real_factors() -> None:
    with pytest.raises(UnapprovedFactorError):
        synthetic_set(reviewed())


@pytest.mark.parametrize("field", ["source", "license", "boundary", "gwp_basis", "approved_by"])
def test_approval_needs_complete_metadata(field: str) -> None:
    with pytest.raises(UnapprovedFactorError, match=field):
        reviewed(**{field: None})


def test_approval_allows_unknown_uncertainty_but_not_another_gwp_basis() -> None:
    assert reviewed(uncertainty=None).missing_metadata() == []
    with pytest.raises(UnapprovedFactorError, match="AR6"):
        reviewed(gwp_basis=GwpBasis.OTHER)


def test_rejects_net_credits_bad_versions_and_duplicates() -> None:
    with pytest.raises(ValueError, match="negative"):
        factor(value=Decimal("-0.1"))
    with pytest.raises(ValueError, match="version"):
        factor(version=0)
    with pytest.raises(ValueError, match="twice"):
        synthetic_set(factor(), factor(version=2))


def test_application_code_contains_no_factors_and_never_allows_synthetic_ones() -> None:
    """Factors come from the approved registry, not from constants in the code."""
    registry_loader = Path(app.__path__[0]) / "modules/science/service.py"
    calls = [
        (path, node)
        for path in Path(app.__path__[0]).rglob("*.py")
        for node in ast.walk(ast.parse(path.read_text(encoding="utf-8")))
        if isinstance(node, ast.Call)
    ]
    assert calls
    for path, call in calls:
        name = call.func.attr if isinstance(call.func, ast.Attribute) else None
        name = call.func.id if isinstance(call.func, ast.Name) else name
        if name == "Factor":
            assert path == registry_loader, f"{path} defines a factor"
            # The loader copies database rows. A literal would be an invented value.
            assert not call.args
            literals = [
                k.arg
                for k in call.keywords
                if not any(isinstance(n, ast.Name) and n.id == "row" for n in ast.walk(k.value))
            ]
            assert not literals, f"{path} sets {literals} without the registry"
        assert all(k.arg != "allow_synthetic" for k in call.keywords), f"{path} allows test factors"
