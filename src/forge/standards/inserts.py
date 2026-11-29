"""Standard brass heat-set threaded insert dimensions (Ruthex / CNC Kitchen)."""

from __future__ import annotations

from dataclasses import dataclass

from forge.dim import Dim

_RUTHEX_DS = "datasheet: https://www.ruthex.de/collections/gewindeeinsaetze"


@dataclass(frozen=True)
class HeatsetInsert:
    """Heat-set brass insert pocket and wall dimensions (mm).

    `depth` is the recommended blind hole depth (insert length + 1.0 mm).
    """

    thread: str
    hole_d: Dim
    depth: Dim
    outer_d: Dim
    min_wall: Dim


INSERT_M2 = HeatsetInsert(
    thread="M2",
    hole_d=Dim(3.2, _RUTHEX_DS),
    depth=Dim(5.0, _RUTHEX_DS),
    outer_d=Dim(3.6, _RUTHEX_DS),
    min_wall=Dim(1.6, _RUTHEX_DS),
)

# Ruthex RX-M2.5x5.7 shares the same 4.6 mm outer shell and 4.0 mm hole as RX-M3x5.7.
INSERT_M2_5 = HeatsetInsert(
    thread="M2.5",
    hole_d=Dim(4.0, _RUTHEX_DS),
    depth=Dim(6.7, _RUTHEX_DS),
    outer_d=Dim(4.6, _RUTHEX_DS),
    min_wall=Dim(1.6, _RUTHEX_DS),
)

INSERT_M3 = HeatsetInsert(
    thread="M3",
    hole_d=Dim(4.0, _RUTHEX_DS),
    depth=Dim(6.7, _RUTHEX_DS),
    outer_d=Dim(4.6, _RUTHEX_DS),
    min_wall=Dim(1.6, _RUTHEX_DS),
)

INSERT_M4 = HeatsetInsert(
    thread="M4",
    hole_d=Dim(5.6, _RUTHEX_DS),
    depth=Dim(9.1, _RUTHEX_DS),
    outer_d=Dim(6.3, _RUTHEX_DS),
    min_wall=Dim(2.1, _RUTHEX_DS),
)

INSERT_M5 = HeatsetInsert(
    thread="M5",
    hole_d=Dim(6.4, _RUTHEX_DS),
    depth=Dim(10.5, _RUTHEX_DS),
    outer_d=Dim(7.1, _RUTHEX_DS),
    min_wall=Dim(2.6, _RUTHEX_DS),
)

HEATSET_INSERTS: dict[str, HeatsetInsert] = {
    "M2": INSERT_M2,
    "M2.5": INSERT_M2_5,
    "M3": INSERT_M3,
    "M4": INSERT_M4,
    "M5": INSERT_M5,
}
