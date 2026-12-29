"""Transport emissions (METHODOLOGY.md, section 5)."""

from fractions import Fraction

from app.modules.carbon.calculation import Component, Provenance, share_of
from app.modules.carbon.units import Conversion, Number, Quantity, Unit


def fuel_used(distance_km: Number, litres_per_100_km: Number) -> Quantity:
    """fuel_L = distance_km x consumption_L_per_100km / 100 (MET-012)."""
    rate = Conversion(Quantity(litres_per_100_km, Unit.LITRE), Quantity(100, Unit.KILOMETRE))
    return rate.apply(Quantity(distance_km, Unit.KILOMETRE))


def car_component(
    *,
    key: str,
    factor_key: str,
    distance_km: Number,
    litres_per_100_km: Number,
    occupants: int,
    provenance: Provenance,
) -> Component:
    """The user's share of a car trip: the vehicle's fuel divided by the occupants."""
    return Component(
        key=key,
        activity="car_fuel",
        factor_key=factor_key,
        quantity=fuel_used(distance_km, litres_per_100_km),
        provenance=provenance,
        share=share_of(1, _positive(occupants)),
    )


def vehicle_component(
    *, key: str, factor_key: str, distance_km: Number, riders: int, provenance: Provenance
) -> Component:
    """A factor per vehicle-km, shared by the people on the vehicle."""
    return Component(
        key=key,
        activity="vehicle_distance",
        factor_key=factor_key,
        quantity=Quantity(distance_km, Unit.KILOMETRE),
        provenance=provenance,
        share=share_of(1, _positive(riders)),
    )


def passenger_component(
    *, key: str, factor_key: str, distance_km: Number, provenance: Provenance
) -> Component:
    """A passenger-km factor already allocates the occupancy (MET-013)."""
    return Component(
        key=key,
        activity="passenger_distance",
        factor_key=factor_key,
        quantity=Quantity(distance_km, Unit.PASSENGER_KILOMETRE),
        provenance=provenance,
        share=Fraction(1),
    )


def _positive(count: int) -> int:
    if isinstance(count, bool) or count < 1:
        raise ValueError("The number of people must be positive")
    return count
