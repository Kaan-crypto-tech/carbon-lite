"""Versioned emission factors and the rules for using them (METHODOLOGY.md, 3.1)."""

from collections.abc import Iterable
from dataclasses import dataclass, fields
from datetime import date
from enum import StrEnum

from app.modules.carbon.units import Number, Unit, exact


class FactorStatus(StrEnum):
    DRAFT = "draft"
    APPROVED = "approved"
    # Replaced by a newer version, but still needed to reproduce old results.
    ARCHIVED = "archived"
    # Invented for tests. Never usable outside them.
    SYNTHETIC = "synthetic"


class GwpBasis(StrEnum):
    AR6_GWP100 = "AR6 GWP100"
    OTHER = "other"


class UnapprovedFactorError(ValueError):
    """The factor may not be used for a result shown to users."""


@dataclass(frozen=True, kw_only=True)
class Factor:
    """Emissions in kg CO2e per one `per` unit. None means explicitly unknown."""

    key: str
    version: int
    value: Number
    per: Unit
    activity: str
    status: FactorStatus
    geography: str | None
    reference_year: int | None
    source: str | None
    source_locator: str | None
    boundary: str | None
    gwp_basis: GwpBasis | None
    methodology: str | None
    license: str | None
    limitations: str | None
    uncertainty: str | None
    approved_by: str | None
    approved_on: date | None

    def __post_init__(self) -> None:
        # Net credits are not supported, so a negative value is always an error.
        exact(self.value, "value")
        if self.version < 1:
            raise ValueError("version starts at 1")
        if self.status in (FactorStatus.APPROVED, FactorStatus.ARCHIVED):
            if missing := self.missing_metadata():
                raise UnapprovedFactorError(
                    f"{self.key} cannot be approved without: {', '.join(missing)}"
                )
            if self.gwp_basis is not GwpBasis.AR6_GWP100:
                raise UnapprovedFactorError(f"{self.key} is not on the {GwpBasis.AR6_GWP100} basis")

    def missing_metadata(self) -> list[str]:
        """Names of unknown fields that block approval. Uncertainty may stay unknown."""
        return [
            field.name
            for field in fields(self)
            if field.name != "uncertainty" and getattr(self, field.name) in (None, "")
        ]


class FactorSet:
    """An immutable release of factors, with one version per factor key."""

    def __init__(
        self, set_id: str, factors: Iterable[Factor], *, allow_synthetic: bool = False
    ) -> None:
        self.set_id = set_id
        self._factors: dict[str, Factor] = {}
        usable = {FactorStatus.APPROVED, FactorStatus.ARCHIVED}
        if allow_synthetic:
            usable = {FactorStatus.SYNTHETIC}
        for factor in factors:
            if factor.status not in usable:
                raise UnapprovedFactorError(f"{factor.key} has status {factor.status}")
            if factor.key in self._factors:
                raise ValueError(f"{factor.key} is in the set twice")
            self._factors[factor.key] = factor

    def get(self, key: str) -> Factor | None:
        return self._factors.get(key)
