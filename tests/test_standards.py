"""Tests for forge.standards pure dimensional tables."""

from __future__ import annotations

from dataclasses import FrozenInstanceError, fields

import pytest

from forge.dim import Dim
from forge.standards import (
    AUDIO_35MM,
    BEARING_608,
    BEARING_623,
    BEARING_625,
    BEARING_MR105,
    BEARINGS,
    CONNECTORS,
    DC_BARREL_55x21,
    HEATSET_INSERTS,
    INSERT_M2,
    INSERT_M2_5,
    INSERT_M3,
    INSERT_M4,
    INSERT_M5,
    JST_PH_2,
    JST_XH_2,
    M2,
    M2_5,
    M3,
    M4,
    M5,
    MAGNET_6x2,
    MAGNET_6x3,
    MAGNET_8x2,
    MAGNET_8x3,
    MAGNET_10x2,
    MAGNETS,
    METRIC_SCREWS,
    MICRO_USB,
    USB_C,
    summary_rows,
    validate_all,
)


def test_validate_all_passes():
    assert validate_all() == []


def test_top_level_reexports_match_tables():
    assert METRIC_SCREWS == {"M2": M2, "M2.5": M2_5, "M3": M3, "M4": M4, "M5": M5}
    assert HEATSET_INSERTS == {
        "M2": INSERT_M2,
        "M2.5": INSERT_M2_5,
        "M3": INSERT_M3,
        "M4": INSERT_M4,
        "M5": INSERT_M5,
    }
    assert BEARINGS == {
        "608": BEARING_608,
        "623": BEARING_623,
        "625": BEARING_625,
        "MR105": BEARING_MR105,
    }
    assert MAGNETS == {
        "6x2": MAGNET_6x2,
        "6x3": MAGNET_6x3,
        "8x2": MAGNET_8x2,
        "8x3": MAGNET_8x3,
        "10x2": MAGNET_10x2,
    }
    assert CONNECTORS == {
        "USB_C": USB_C,
        "MICRO_USB": MICRO_USB,
        "AUDIO_35MM": AUDIO_35MM,
        "DC_BARREL_55x21": DC_BARREL_55x21,
        "JST_PH_2": JST_PH_2,
        "JST_XH_2": JST_XH_2,
    }


def test_every_dimension_is_sourced_dim():
    all_tables = (METRIC_SCREWS, HEATSET_INSERTS, BEARINGS, MAGNETS, CONNECTORS)
    for table in all_tables:
        for entry in table.values():
            for f in fields(entry):
                if f.name in {"code", "thread"}:
                    continue
                val = getattr(entry, f.name)
                if val is None:
                    continue
                assert isinstance(val, Dim), f"{entry}.{f.name} is not a Dim"
                assert isinstance(val, float)
                assert val.source.startswith(("standard: ", "datasheet: ", "measured "))


def test_entries_are_frozen():
    with pytest.raises(FrozenInstanceError):
        M3.nominal_d = Dim(3.1, "standard: ISO-261")  # type: ignore[misc]
    with pytest.raises(FrozenInstanceError):
        BEARING_608.outer_d = Dim(23.0, "standard: ISO-15")  # type: ignore[misc]


def test_canonical_reference_values():
    # M3 (ISO 273 / ISO 4762 / DIN 934 / ISO 2306)
    assert M3.nominal_d == 3.0
    assert M3.clearance_close == 3.2
    assert M3.clearance_normal == 3.4
    assert M3.shcs_head_d == 5.5
    assert M3.shcs_head_h == 3.0
    assert M3.nut_af == 5.5
    assert M3.nut_h == 2.4
    assert M3.pilot_d == 2.5
    assert M3.clearance_normal / 2 == pytest.approx(1.7)

    # M3 heat-set insert (Ruthex / CNC Kitchen)
    assert INSERT_M3.hole_d == 4.0
    assert INSERT_M3.outer_d == 4.6
    assert INSERT_M3.min_wall == 1.6

    # 608 skate bearing (ISO 15)
    assert (BEARING_608.inner_d, BEARING_608.outer_d, BEARING_608.width) == (8.0, 22.0, 7.0)

    # 6x2 magnet
    assert MAGNET_6x2.diameter == 6.0
    assert MAGNET_6x2.height == 2.0
    assert MAGNET_6x2.press_fit_d > MAGNET_6x2.diameter
    assert MAGNET_6x2.glue_fit_d > MAGNET_6x2.press_fit_d

    # USB-C connector
    assert USB_C.cutout_w == 9.0
    assert USB_C.cutout_h == 3.2
    assert USB_C.cutout_r == 1.6
    assert USB_C.boot_w is not None and USB_C.boot_w > USB_C.cutout_w


def test_summary_rows_cover_all_standards():
    rows = summary_rows()
    expected_total = (
        len(METRIC_SCREWS)
        + len(HEATSET_INSERTS)
        + len(BEARINGS)
        + len(MAGNETS)
        + len(CONNECTORS)
    )
    assert len(rows) == expected_total
    categories = {cat for cat, _, _ in rows}
    assert categories == {"fastener", "insert", "bearing", "magnet", "connector"}
    for cat, name, summary in rows:
        assert cat and name and summary.endswith(" mm")
