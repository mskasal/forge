"""Pure dimensional tables for immutable ISO/DIN/industry hardware standards."""

from __future__ import annotations

import math
from dataclasses import fields

from forge.dim import Dim
from forge.standards.bearings import (
    BEARING_608,
    BEARING_623,
    BEARING_625,
    BEARING_MR105,
    BEARINGS,
    Bearing,
)
from forge.standards.connectors import (
    AUDIO_35MM,
    CONNECTORS,
    DC_BARREL_55x21,
    JST_PH_2,
    JST_XH_2,
    MICRO_USB,
    USB_C,
    Connector,
)
from forge.standards.fasteners import (
    M2,
    M2_5,
    M3,
    M4,
    M5,
    METRIC_SCREWS,
    MetricScrew,
)
from forge.standards.inserts import (
    HEATSET_INSERTS,
    INSERT_M2,
    INSERT_M2_5,
    INSERT_M3,
    INSERT_M4,
    INSERT_M5,
    HeatsetInsert,
)
from forge.standards.magnets import (
    MAGNET_6x2,
    MAGNET_6x3,
    MAGNET_8x2,
    MAGNET_8x3,
    MAGNET_10x2,
    MAGNETS,
    Magnet,
)

__all__ = [
    # Types
    "MetricScrew",
    "HeatsetInsert",
    "Bearing",
    "Magnet",
    "Connector",
    # Tables
    "METRIC_SCREWS",
    "HEATSET_INSERTS",
    "BEARINGS",
    "MAGNETS",
    "CONNECTORS",
    # Fasteners
    "M2",
    "M2_5",
    "M3",
    "M4",
    "M5",
    # Inserts
    "INSERT_M2",
    "INSERT_M2_5",
    "INSERT_M3",
    "INSERT_M4",
    "INSERT_M5",
    # Bearings
    "BEARING_608",
    "BEARING_623",
    "BEARING_625",
    "BEARING_MR105",
    # Magnets
    "MAGNET_6x2",
    "MAGNET_6x3",
    "MAGNET_8x2",
    "MAGNET_8x3",
    "MAGNET_10x2",
    # Connectors
    "USB_C",
    "MICRO_USB",
    "AUDIO_35MM",
    "DC_BARREL_55x21",
    "JST_PH_2",
    "JST_XH_2",
    # Helpers
    "validate_all",
    "summary_rows",
]


def _check_dim_fields(
    label: str,
    entry: object,
    *,
    allow_zero: set[str] | None = None,
    allow_none: set[str] | None = None,
) -> list[str]:
    errors: list[str] = []
    allow_zero = allow_zero or set()
    allow_none = allow_none or set()
    for f in fields(entry):  # type: ignore[arg-type]
        if f.name in {"code", "thread"}:
            continue
        val = getattr(entry, f.name)
        if val is None:
            if f.name in allow_none:
                continue
            errors.append(f"{label}.{f.name}: unexpected None")
            continue
        if not isinstance(val, Dim):
            errors.append(f"{label}.{f.name}: expected Dim, got {type(val).__name__}")
            continue
        if not math.isfinite(float(val)):
            errors.append(f"{label}.{f.name}: non-finite value {val!r}")
        elif f.name in allow_zero:
            if val < 0:
                errors.append(f"{label}.{f.name}: must be >= 0, got {val}")
        elif val <= 0:
            errors.append(f"{label}.{f.name}: must be > 0, got {val}")
    return errors


def validate_all() -> list[str]:
    """Validate all standard entries for `Dim` provenance and physical consistency."""
    errors: list[str] = []

    for key, screw in METRIC_SCREWS.items():
        label = f"fasteners.{key}"
        errors.extend(_check_dim_fields(label, screw))
        if not (screw.pilot_d < screw.nominal_d < screw.clearance_close < screw.clearance_normal):
            errors.append(
                f"{label}: expected pilot_d < nominal_d < clearance_close < clearance_normal"
            )
        if screw.shcs_head_d <= screw.nominal_d:
            errors.append(f"{label}: shcs_head_d must exceed nominal_d")
        if screw.nut_af <= screw.nominal_d:
            errors.append(f"{label}: nut_af must exceed nominal_d")

    for key, ins in HEATSET_INSERTS.items():
        label = f"inserts.{key}"
        errors.extend(_check_dim_fields(label, ins))
        if ins.outer_d <= ins.hole_d:
            errors.append(f"{label}: outer_d must exceed hole_d")

    for key, brg in BEARINGS.items():
        label = f"bearings.{key}"
        errors.extend(_check_dim_fields(label, brg))
        if brg.outer_d <= brg.inner_d:
            errors.append(f"{label}: outer_d must exceed inner_d")

    for key, mag in MAGNETS.items():
        label = f"magnets.{key}"
        errors.extend(_check_dim_fields(label, mag))
        if not (mag.diameter < mag.press_fit_d < mag.glue_fit_d):
            errors.append(f"{label}: expected diameter < press_fit_d < glue_fit_d")

    for key, conn in CONNECTORS.items():
        label = f"connectors.{key}"
        errors.extend(
            _check_dim_fields(
                label,
                conn,
                allow_zero={"cutout_r"},
                allow_none={"boot_w", "boot_h", "boot_depth"},
            )
        )
        max_r = min(conn.cutout_w, conn.cutout_h) / 2.0
        if conn.cutout_r > max_r + 1e-6:
            errors.append(f"{label}: cutout_r ({conn.cutout_r}) exceeds half min cutout ({max_r})")
        if conn.boot_w is not None and conn.boot_w < conn.cutout_w:
            errors.append(f"{label}: boot_w must be >= cutout_w")
        if conn.boot_h is not None and conn.boot_h < conn.cutout_h:
            errors.append(f"{label}: boot_h must be >= cutout_h")

    return errors


def _fmt(val: float) -> str:
    return f"{val:g}"


def summary_rows() -> list[tuple[str, str, str]]:
    """Return `(category_key, name, compact_dims_summary)` rows for CLI catalog output."""
    rows: list[tuple[str, str, str]] = []

    for key, s in METRIC_SCREWS.items():
        name = key.replace(".", "_")
        rows.append(
            (
                "fastener",
                name,
                f"d={_fmt(s.nominal_d)}, clr={_fmt(s.clearance_close)}/{_fmt(s.clearance_normal)}, "
                f"head={_fmt(s.shcs_head_d)}x{_fmt(s.shcs_head_h)}, "
                f"nut={_fmt(s.nut_af)}x{_fmt(s.nut_h)}, pilot={_fmt(s.pilot_d)} mm",
            )
        )

    for key, ins in HEATSET_INSERTS.items():
        name = f"INSERT_{key.replace('.', '_')}"
        rows.append(
            (
                "insert",
                name,
                f"hole={_fmt(ins.hole_d)}, depth={_fmt(ins.depth)}, "
                f"od={_fmt(ins.outer_d)}, wall>={_fmt(ins.min_wall)} mm",
            )
        )

    for key, b in BEARINGS.items():
        rows.append(
            (
                "bearing",
                f"BEARING_{key}",
                f"id={_fmt(b.inner_d)}, od={_fmt(b.outer_d)}, w={_fmt(b.width)} mm",
            )
        )

    for key, m in MAGNETS.items():
        rows.append(
            (
                "magnet",
                f"MAGNET_{key}",
                f"d={_fmt(m.diameter)}, h={_fmt(m.height)}, "
                f"press={_fmt(m.press_fit_d)}, glue={_fmt(m.glue_fit_d)} mm",
            )
        )

    for key, c in CONNECTORS.items():
        summary = f"cutout={_fmt(c.cutout_w)}x{_fmt(c.cutout_h)} r={_fmt(c.cutout_r)}"
        if c.boot_w is not None and c.boot_h is not None and c.boot_depth is not None:
            summary += f", boot={_fmt(c.boot_w)}x{_fmt(c.boot_h)}x{_fmt(c.boot_depth)}"
        rows.append(("connector", key, f"{summary} mm"))

    return rows
