"""Synthetic factors for arithmetic tests. They describe nothing real."""

from datetime import date
from decimal import Decimal
from typing import Any

from app.modules.carbon.factors import Factor, FactorSet, FactorStatus, GwpBasis
from app.modules.carbon.units import Unit


def factor(**changes: Any) -> Factor:  # noqa: ANN401 - forwards any field
    values: dict[str, Any] = {
        "key": "synthetic",
        "version": 1,
        "value": Decimal(2),
        "per": Unit.KILOGRAM,
        "activity": "synthetic-activity",
        "status": FactorStatus.SYNTHETIC,
        "geography": None,
        "reference_year": None,
        "source": None,
        "source_locator": None,
        "boundary": None,
        "gwp_basis": None,
        "methodology": None,
        "license": None,
        "limitations": "Invented for tests",
        "uncertainty": None,
        "approved_by": None,
        "approved_on": None,
    }
    return Factor(**(values | changes))


def reviewed(**changes: Any) -> Factor:  # noqa: ANN401 - forwards any field
    """A factor with complete metadata, to test the approval rules."""
    values: dict[str, Any] = {
        "status": FactorStatus.APPROVED,
        "geography": "synthetic",
        "reference_year": 2000,
        "source": "synthetic",
        "source_locator": "synthetic",
        "boundary": "synthetic",
        "gwp_basis": GwpBasis.AR6_GWP100,
        "methodology": "synthetic",
        "license": "synthetic",
        "approved_by": "synthetic",
        "approved_on": date(2000, 1, 1),
    }
    return factor(**(values | changes))


def synthetic_set(*factors: Factor, set_id: str = "synthetic-1") -> FactorSet:
    return FactorSet(set_id, factors, allow_synthetic=True)
