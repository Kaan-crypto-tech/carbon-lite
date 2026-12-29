"""Helpers shared by the service and the category modules."""

from dataclasses import dataclass
from decimal import Decimal
from fractions import Fraction
from http import HTTPStatus

from app.core.errors import AppError
from app.modules.carbon.calculation import Component
from app.modules.carbon.units import Quantity
from app.modules.consumption.schemas import CalculationMethod, UncomputableReason


def invalid(code: str, *path: str) -> AppError:
    return AppError(
        HTTPStatus.UNPROCESSABLE_ENTITY,
        "VALIDATION_ERROR",
        "Some fields are invalid.",
        details={"fields": [{"path": list(path), "code": code}]},
    )


def decimal(value: Fraction) -> Decimal:
    return Decimal(value.numerator) / Decimal(value.denominator)


def exact(value: float) -> Decimal:
    """The number as it was typed. The binary float itself is not exact."""
    return Decimal(str(value))


@dataclass(frozen=True)
class Outcome:
    """What a category module decided for one stored entry."""

    quantity: Quantity
    share: Fraction = Fraction(1)
    component: Component | None = None
    uncomputable: UncomputableReason | None = None
    method: CalculationMethod = CalculationMethod.EMISSION_FACTOR
