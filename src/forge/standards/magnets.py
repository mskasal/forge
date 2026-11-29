"""Standard cylindrical neodymium disc magnet dimensions and FDM pocket fits."""

from __future__ import annotations

from dataclasses import dataclass

from forge.dim import Dim

_NOMINAL = "standard: NdFeB-disc"
_PRESS = "standard: FDM-press-fit"
_GLUE = "standard: FDM-glue-fit"


@dataclass(frozen=True)
class Magnet:
    """Cylindrical disc magnet dimensions and recommended FDM pocket diameters (mm)."""

    code: str
    diameter: Dim
    height: Dim
    press_fit_d: Dim
    glue_fit_d: Dim


MAGNET_6x2 = Magnet(
    code="6x2",
    diameter=Dim(6.0, _NOMINAL),
    height=Dim(2.0, _NOMINAL),
    press_fit_d=Dim(6.1, _PRESS),
    glue_fit_d=Dim(6.25, _GLUE),
)

MAGNET_6x3 = Magnet(
    code="6x3",
    diameter=Dim(6.0, _NOMINAL),
    height=Dim(3.0, _NOMINAL),
    press_fit_d=Dim(6.1, _PRESS),
    glue_fit_d=Dim(6.25, _GLUE),
)

MAGNET_8x2 = Magnet(
    code="8x2",
    diameter=Dim(8.0, _NOMINAL),
    height=Dim(2.0, _NOMINAL),
    press_fit_d=Dim(8.1, _PRESS),
    glue_fit_d=Dim(8.25, _GLUE),
)

MAGNET_8x3 = Magnet(
    code="8x3",
    diameter=Dim(8.0, _NOMINAL),
    height=Dim(3.0, _NOMINAL),
    press_fit_d=Dim(8.1, _PRESS),
    glue_fit_d=Dim(8.25, _GLUE),
)

MAGNET_10x2 = Magnet(
    code="10x2",
    diameter=Dim(10.0, _NOMINAL),
    height=Dim(2.0, _NOMINAL),
    press_fit_d=Dim(10.1, _PRESS),
    glue_fit_d=Dim(10.25, _GLUE),
)

MAGNETS: dict[str, Magnet] = {
    "6x2": MAGNET_6x2,
    "6x3": MAGNET_6x3,
    "8x2": MAGNET_8x2,
    "8x3": MAGNET_8x3,
    "10x2": MAGNET_10x2,
}
