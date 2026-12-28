"""Food emissions (METHODOLOGY.md, section 4)."""

from app.modules.carbon.calculation import Component, Provenance
from app.modules.carbon.units import Conversion, Number, Quantity, Unit


def food_mass(amount: Number, unit: Unit, portion_mass_g: Number | None = None) -> Quantity:
    """The logged amount in grams. Portions need a sourced portion mass (MET-007)."""
    quantity = Quantity(amount, unit)
    if unit is not Unit.ITEM:
        return quantity.to(Unit.GRAM)
    if portion_mass_g is None:
        raise ValueError("This food has no standard portion")
    portion = Conversion(Quantity(portion_mass_g, Unit.GRAM), Quantity(1, Unit.ITEM))
    return portion.apply(quantity)


def food_component(
    *, key: str, factor_key: str, basis: str, mass: Quantity, provenance: Provenance
) -> Component:
    """One food entry.

    The basis (raw, cooked or as sold) is part of the activity, so the engine
    refuses a raw factor for a cooked mass.
    """
    return Component(
        key=key,
        activity=f"food_mass_{basis}",
        factor_key=factor_key,
        quantity=mass,
        provenance=provenance,
    )
