"""Emissions of single components and their total (METHODOLOGY.md, section 3)."""

from collections.abc import Iterable
from dataclasses import dataclass
from enum import StrEnum
from fractions import Fraction

from app.modules.carbon.factors import FactorSet
from app.modules.carbon.units import Number, Quantity, exact

# Increase this when a change here can alter a result (METHODOLOGY.md, 16).
METHOD_VERSION = 1


class Provenance(StrEnum):
    """Where a quantity came from. A missing quantity is None, not a provenance."""

    MEASURED = "measured"
    USER_REPORTED = "user_reported"
    APPROXIMATE = "approximate"
    SCIENTIFIC_DEFAULT = "scientific_default"
    ML_ESTIMATED = "ml_estimated"


class Uncomputable(StrEnum):
    MISSING_QUANTITY = "missing_quantity"
    MISSING_FACTOR = "missing_factor"


def share_of(part: Number, whole: Number) -> Fraction:
    """A fraction of a whole: one of two passengers, or 2 of 730 days."""
    total = exact(whole, "whole")
    if total == 0:
        raise ValueError("whole must not be zero")
    return exact(part, "part") / total


@dataclass(frozen=True, kw_only=True)
class Component:
    """One attributable source of emissions.

    `key` identifies the real-world source. Views that show the same source in
    two categories use the same key, so it is counted once (REQ-CALC-002).
    """

    key: str
    activity: str
    factor_key: str
    quantity: Quantity | None
    provenance: Provenance | None
    share: Fraction = Fraction(1)

    def __post_init__(self) -> None:
        if (self.quantity is None) != (self.provenance is None):
            raise ValueError("A quantity needs a provenance, and a missing one has none")
        if not 0 <= self.share <= 1:
            raise ValueError("share must be between 0 and 1")


@dataclass(frozen=True, kw_only=True)
class ComponentResult:
    """A result with everything needed to explain and reproduce it."""

    component: Component
    factor_set_id: str
    method_version: int
    factor_version: int | None = None
    normalized: Quantity | None = None
    # Exact and unrounded. None means uncomputable, never zero (REQ-CALC-010).
    kg_co2e: Fraction | None = None
    uncomputable: Uncomputable | None = None


@dataclass(frozen=True)
class Total:
    """The sum of the computable components, and the keys that are missing."""

    kg_co2e: Fraction | None
    uncomputable_keys: tuple[str, ...]

    @property
    def complete(self) -> bool:
        return self.kg_co2e is not None and not self.uncomputable_keys


def calculate(component: Component, factors: FactorSet) -> ComponentResult:
    def uncomputable(reason: Uncomputable) -> ComponentResult:
        return ComponentResult(
            component=component,
            factor_set_id=factors.set_id,
            method_version=METHOD_VERSION,
            uncomputable=reason,
        )

    if component.quantity is None:
        return uncomputable(Uncomputable.MISSING_QUANTITY)
    factor = factors.get(component.factor_key)
    if factor is None:
        return uncomputable(Uncomputable.MISSING_FACTOR)
    if factor.activity != component.activity:
        raise ValueError(f"{factor.key} is for {factor.activity}, not {component.activity}")
    normalized = component.quantity.to(factor.per)
    return ComponentResult(
        component=component,
        factor_set_id=factors.set_id,
        method_version=METHOD_VERSION,
        factor_version=factor.version,
        normalized=normalized,
        kg_co2e=Fraction(normalized.amount) * Fraction(factor.value) * component.share,
    )


def total(results: Iterable[ComponentResult]) -> Total:
    """Sum results, counting each component key once.

    Two different results for one key are a conflict that has to be reconciled
    first; picking one here would hide it.
    """
    unique: dict[str, ComponentResult] = {}
    for result in results:
        key = result.component.key
        if unique.setdefault(key, result) != result:
            raise ValueError(f"Conflicting results for component {key}")
    known = [r.kg_co2e for r in unique.values() if r.kg_co2e is not None]
    return Total(
        kg_co2e=sum(known, Fraction(0)) if known else None,
        uncomputable_keys=tuple(k for k, r in unique.items() if r.kg_co2e is None),
    )
