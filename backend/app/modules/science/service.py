from dataclasses import dataclass
from typing import Any
from uuid import UUID

from app.core.database import Connection
from app.modules.carbon.factors import Factor, FactorSet, FactorStatus, GwpBasis
from app.modules.carbon.units import Unit
from app.modules.science import repository
from app.modules.science.schemas import Food, FoodCatalog, FoodGroup, LocalizedName


@dataclass(frozen=True)
class ActiveFactors:
    """The factor set in use. `id` is None and the set is empty if there is none."""

    id: UUID | None
    factors: FactorSet
    version_ids: dict[str, UUID]


def _factor(row: dict[str, Any]) -> Factor:
    return Factor(
        key=row["factor_key"],
        version=row["version"],
        value=row["value"],
        per=Unit(row["unit"]),
        activity=row["activity"],
        status=FactorStatus(row["status"]),
        geography=row["geography"],
        reference_year=row["reference_year"],
        source=row["source"],
        source_locator=row["source_locator"],
        boundary=row["boundary"],
        gwp_basis=GwpBasis(row["gwp_basis"]),
        methodology=row["methodology"],
        license=row["license"],
        limitations=row["limitations"],
        uncertainty=row["uncertainty"],
        approved_by=row["approved_by"],
        approved_on=row["approved_on"],
    )


async def active_factors(connection: Connection) -> ActiveFactors:
    # FactorSet refuses anything that is not approved, such as test factors.
    active = await repository.active_factor_set(connection)
    if active is None:
        return ActiveFactors(None, FactorSet("none", []), {})
    rows = await repository.factors(connection, active["id"])
    return ActiveFactors(
        active["id"],
        FactorSet(active["key"], map(_factor, rows)),
        {row["factor_key"]: row["id"] for row in rows},
    )


async def food_catalog(connection: Connection) -> FoodCatalog:
    active = await active_factors(connection)
    foods: dict[str, list[Food]] = {}
    for row in await repository.foods(connection):
        key = row["factor_key"]
        foods.setdefault(row["group_key"], []).append(
            Food(
                key=row["key"],
                name=LocalizedName(tr=row["name_tr"], en=row["name_en"]),
                basis=row["basis"],
                portion_mass_g=row["portion_mass_g"],
                calculable=key is not None and active.factors.get(key) is not None,
            )
        )
    return FoodCatalog(
        groups=[
            FoodGroup(
                key=group["key"],
                name=LocalizedName(tr=group["name_tr"], en=group["name_en"]),
                foods=foods.get(group["key"], []),
            )
            for group in await repository.food_groups(connection)
        ]
    )
