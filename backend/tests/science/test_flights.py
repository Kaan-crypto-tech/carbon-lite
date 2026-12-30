"""Great-circle distances and airport search words (MET-014)."""

from decimal import Decimal

import pytest

from app.modules.carbon.transport import great_circle_km
from app.modules.science.airports import fold


def point(latitude: str, longitude: str) -> tuple[Decimal, Decimal]:
    return Decimal(latitude), Decimal(longitude)


@pytest.mark.parametrize(
    ("origin", "destination", "expected"),
    [
        # By hand on a sphere of radius 6371.0088 km: a quarter and half of the
        # circumference 40030.2 km, and one degree of it.
        (point("0", "0"), point("0", "90"), Decimal("10007.6")),
        (point("90", "0"), point("-90", "0"), Decimal("20015.1")),
        (point("10", "20"), point("11", "20"), Decimal("111.2")),
        # The shorter way crosses the date line: two degrees, not 358.
        (point("0", "179"), point("0", "-179"), Decimal("222.4")),
        (point("5", "5"), point("5", "5"), Decimal("0.0")),
    ],
)
def test_known_distances(
    origin: tuple[Decimal, Decimal], destination: tuple[Decimal, Decimal], expected: Decimal
) -> None:
    assert great_circle_km(origin, destination) == expected
    assert great_circle_km(destination, origin) == expected


def test_search_ignores_case_accents_and_punctuation() -> None:
    assert {fold(text) for text in ("İzmir", "IZMIR", "ızmir", " izmir ")} == {"izmir"}  # noqa: RUF001
    assert fold("Muğla/Dalaman (DLM)") == "mugla dalaman dlm"
    assert fold("%_'") == ""
