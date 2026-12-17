"""Quantities with units, kept exact.

Amounts are fractions internally, so nothing is rounded before display
(MET-043). Floats are rejected because 0.1 is already inexact as a float.
"""

from dataclasses import dataclass
from decimal import Decimal
from enum import StrEnum
from fractions import Fraction

type Number = int | Decimal | Fraction


class Dimension(StrEnum):
    MASS = "mass"
    VOLUME = "volume"
    ENERGY = "energy"
    DISTANCE = "distance"
    PASSENGER_DISTANCE = "passenger_distance"
    TIME = "time"
    ITEM = "item"


class Unit(StrEnum):
    GRAM = "g"
    KILOGRAM = "kg"
    MILLILITRE = "mL"
    LITRE = "L"
    CUBIC_METRE = "m3"
    WATT_HOUR = "Wh"
    KILOWATT_HOUR = "kWh"
    METRE = "m"
    KILOMETRE = "km"
    PASSENGER_KILOMETRE = "passenger-km"
    MINUTE = "min"
    HOUR = "h"
    DAY = "day"
    ITEM = "item"


# Each unit's dimension and size relative to the other units of that dimension.
# These are exact definitions. Anything that depends on the substance or the
# context (density, portion size, raw/cooked yield) is a Conversion instead.
_UNITS: dict[Unit, tuple[Dimension, Fraction]] = {
    Unit.GRAM: (Dimension.MASS, Fraction(1, 1000)),
    Unit.KILOGRAM: (Dimension.MASS, Fraction(1)),
    Unit.MILLILITRE: (Dimension.VOLUME, Fraction(1, 1000)),
    Unit.LITRE: (Dimension.VOLUME, Fraction(1)),
    Unit.CUBIC_METRE: (Dimension.VOLUME, Fraction(1000)),
    Unit.WATT_HOUR: (Dimension.ENERGY, Fraction(1, 1000)),
    Unit.KILOWATT_HOUR: (Dimension.ENERGY, Fraction(1)),
    Unit.METRE: (Dimension.DISTANCE, Fraction(1, 1000)),
    Unit.KILOMETRE: (Dimension.DISTANCE, Fraction(1)),
    Unit.PASSENGER_KILOMETRE: (Dimension.PASSENGER_DISTANCE, Fraction(1)),
    Unit.MINUTE: (Dimension.TIME, Fraction(1, 60)),
    Unit.HOUR: (Dimension.TIME, Fraction(1)),
    Unit.DAY: (Dimension.TIME, Fraction(24)),
    Unit.ITEM: (Dimension.ITEM, Fraction(1)),
}


class IncompatibleUnitsError(ValueError):
    """The units measure different things, for example litres and kilograms."""


def exact(value: Number, name: str) -> Fraction:
    """Return a finite, non-negative number as a fraction, or raise (MET-044)."""
    if isinstance(value, bool) or not isinstance(value, int | Decimal | Fraction):
        raise TypeError(f"{name} must be an int, Decimal or Fraction")
    if isinstance(value, Decimal) and not value.is_finite():
        raise ValueError(f"{name} must be finite")
    if value < 0:
        raise ValueError(f"{name} must not be negative")
    return Fraction(value)


@dataclass(frozen=True)
class Quantity:
    amount: Number
    unit: Unit

    def __post_init__(self) -> None:
        exact(self.amount, "amount")

    def to(self, unit: Unit) -> "Quantity":
        dimension, size = _UNITS[self.unit]
        target_dimension, target_size = _UNITS[unit]
        if dimension != target_dimension:
            raise IncompatibleUnitsError(f"Cannot convert {self.unit} to {unit}")
        return Quantity(exact(self.amount, "amount") * size / target_size, unit)


@dataclass(frozen=True)
class Conversion:
    """A context-dependent rate, such as 6 L of fuel per 100 km.

    Real rates are sourced and versioned like factors (MET-042).
    """

    result: Quantity
    per: Quantity

    def __post_init__(self) -> None:
        if self.per.amount == 0:
            raise ValueError("A conversion cannot be per zero")

    def apply(self, quantity: Quantity) -> Quantity:
        times = Fraction(quantity.to(self.per.unit).amount) / Fraction(self.per.amount)
        return Quantity(Fraction(self.result.amount) * times, self.result.unit)
