"""ISO/DIN metric fastener dimensional tables."""

from __future__ import annotations

from dataclasses import dataclass

from forge.dim import Dim

_ISO_261 = "standard: ISO-261"
_ISO_273 = "standard: ISO-273"
_ISO_4762 = "standard: ISO-4762"
_DIN_934 = "standard: DIN-934"
_ISO_2306 = "standard: ISO-2306"


@dataclass(frozen=True)
class MetricScrew:
    """Dimensional specification for a standard metric machine screw (mm)."""

    code: str
    nominal_d: Dim
    clearance_close: Dim
    clearance_normal: Dim
    shcs_head_d: Dim
    shcs_head_h: Dim
    nut_af: Dim
    nut_h: Dim
    pilot_d: Dim


M2 = MetricScrew(
    code="M2",
    nominal_d=Dim(2.0, _ISO_261),
    clearance_close=Dim(2.2, _ISO_273),
    clearance_normal=Dim(2.4, _ISO_273),
    shcs_head_d=Dim(3.8, _ISO_4762),
    shcs_head_h=Dim(2.0, _ISO_4762),
    nut_af=Dim(4.0, _DIN_934),
    nut_h=Dim(1.6, _DIN_934),
    pilot_d=Dim(1.6, _ISO_2306),
)

M2_5 = MetricScrew(
    code="M2.5",
    nominal_d=Dim(2.5, _ISO_261),
    clearance_close=Dim(2.7, _ISO_273),
    clearance_normal=Dim(2.9, _ISO_273),
    shcs_head_d=Dim(4.5, _ISO_4762),
    shcs_head_h=Dim(2.5, _ISO_4762),
    nut_af=Dim(5.0, _DIN_934),
    nut_h=Dim(2.0, _DIN_934),
    pilot_d=Dim(2.05, _ISO_2306),
)

M3 = MetricScrew(
    code="M3",
    nominal_d=Dim(3.0, _ISO_261),
    clearance_close=Dim(3.2, _ISO_273),
    clearance_normal=Dim(3.4, _ISO_273),
    shcs_head_d=Dim(5.5, _ISO_4762),
    shcs_head_h=Dim(3.0, _ISO_4762),
    nut_af=Dim(5.5, _DIN_934),
    nut_h=Dim(2.4, _DIN_934),
    pilot_d=Dim(2.5, _ISO_2306),
)

M4 = MetricScrew(
    code="M4",
    nominal_d=Dim(4.0, _ISO_261),
    clearance_close=Dim(4.3, _ISO_273),
    clearance_normal=Dim(4.5, _ISO_273),
    shcs_head_d=Dim(7.0, _ISO_4762),
    shcs_head_h=Dim(4.0, _ISO_4762),
    nut_af=Dim(7.0, _DIN_934),
    nut_h=Dim(3.2, _DIN_934),
    pilot_d=Dim(3.3, _ISO_2306),
)

M5 = MetricScrew(
    code="M5",
    nominal_d=Dim(5.0, _ISO_261),
    clearance_close=Dim(5.3, _ISO_273),
    clearance_normal=Dim(5.5, _ISO_273),
    shcs_head_d=Dim(8.5, _ISO_4762),
    shcs_head_h=Dim(5.0, _ISO_4762),
    nut_af=Dim(8.0, _DIN_934),
    nut_h=Dim(4.0, _DIN_934),
    pilot_d=Dim(4.2, _ISO_2306),
)

METRIC_SCREWS: dict[str, MetricScrew] = {
    "M2": M2,
    "M2.5": M2_5,
    "M3": M3,
    "M4": M4,
    "M5": M5,
}
