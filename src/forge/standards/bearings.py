"""ISO 15 standard deep-groove ball bearing dimensions."""

from __future__ import annotations

from dataclasses import dataclass

from forge.dim import Dim

_ISO_15 = "standard: ISO-15"


@dataclass(frozen=True)
class Bearing:
    """Deep-groove ball bearing boundary dimensions (mm)."""

    code: str
    inner_d: Dim
    outer_d: Dim
    width: Dim


BEARING_608 = Bearing(
    code="608",
    inner_d=Dim(8.0, _ISO_15),
    outer_d=Dim(22.0, _ISO_15),
    width=Dim(7.0, _ISO_15),
)

BEARING_623 = Bearing(
    code="623",
    inner_d=Dim(3.0, _ISO_15),
    outer_d=Dim(10.0, _ISO_15),
    width=Dim(4.0, _ISO_15),
)

BEARING_625 = Bearing(
    code="625",
    inner_d=Dim(5.0, _ISO_15),
    outer_d=Dim(16.0, _ISO_15),
    width=Dim(5.0, _ISO_15),
)

BEARING_MR105 = Bearing(
    code="MR105",
    inner_d=Dim(5.0, _ISO_15),
    outer_d=Dim(10.0, _ISO_15),
    width=Dim(4.0, _ISO_15),
)

BEARINGS: dict[str, Bearing] = {
    "608": BEARING_608,
    "623": BEARING_623,
    "625": BEARING_625,
    "MR105": BEARING_MR105,
}
