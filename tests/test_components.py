"""Tests for the verified standard component library (forge.components)."""

from __future__ import annotations

from types import ModuleType

import pytest

from forge import components as comp
from forge.dim import Dim

EXPECTED_SLUGS = {
    "cell_18650",
    "esp32_devkitc",
    "led_3mm",
    "led_5mm",
    "nema17",
    "raspberry_pi_4",
    "raspberry_pi_5",
    "raspberry_pi_pico",
    "raspberry_pi_zero_2_w",
    "rotary_encoder_ec11",
    "servo_sg90",
    "tactile_12x12",
    "tactile_6x6",
}


def test_all_expected_components_present():
    mods = comp.all_components()
    assert EXPECTED_SLUGS.issubset(mods.keys())


@pytest.mark.parametrize("slug", sorted(EXPECTED_SLUGS))
def test_component_validates_and_builds_centered_solid_on_z0(slug: str):
    mod = comp.all_components()[slug]
    assert comp.validate(mod) == []

    # Every component must have sourced Dim constants (datasheet or standard)
    mod_dims = comp.dims(mod)
    assert mod_dims
    for d in mod_dims.values():
        assert d.source.startswith(("datasheet: ", "standard: "))

    shape = mod.body()
    assert shape.is_valid
    assert len(shape.solids()) == 1

    bb = shape.bounding_box()
    assert bb.min.Z == pytest.approx(0.0, abs=1e-3)
    assert (bb.min.X + bb.max.X) / 2.0 == pytest.approx(0.0, abs=1e-3)
    assert (bb.min.Y + bb.max.Y) / 2.0 == pytest.approx(0.0, abs=1e-3)

    if callable(getattr(mod, "mounting_holes", None)):
        for hx, hy in mod.mounting_holes():
            assert bb.min.X < hx < bb.max.X, f"{slug} hole x={hx} outside [{bb.min.X}, {bb.max.X}]"
            assert bb.min.Y < hy < bb.max.Y, f"{slug} hole y={hy} outside [{bb.min.Y}, {bb.max.Y}]"


def test_all_components_have_category():
    mods = comp.all_components()
    for slug in EXPECTED_SLUGS:
        assert isinstance(getattr(mods[slug], "CATEGORY", None), str)
        assert mods[slug].CATEGORY in {"board", "indicator", "input", "actuator", "power"}


def test_raspberry_pi_boards_dimensions_and_holes():
    mods = comp.all_components()

    # Zero 2 W: 65 x 30 x 1.4, holes 58 x 23 symmetric
    z2w = mods["raspberry_pi_zero_2_w"]
    bb = z2w.body().bounding_box()
    assert (bb.size.X, bb.size.Y, bb.size.Z) == pytest.approx((65.0, 30.0, 1.4), abs=0.05)
    holes = z2w.mounting_holes()
    assert len(holes) == 4
    xs = sorted({round(x, 3) for x, _ in holes})
    ys = sorted({round(y, 3) for _, y in holes})
    assert xs == [-29.0, 29.0]
    assert ys == [-11.5, 11.5]

    # RPi 4 & 5: 85 x 56, 1.4 vs 1.6 thick, 58 x 49 holes offset from -X edge by 3.5 mm
    for slug, thickness in [("raspberry_pi_4", 1.4), ("raspberry_pi_5", 1.6)]:
        rpi = mods[slug]
        bb = rpi.body().bounding_box()
        assert (bb.size.X, bb.size.Y, bb.size.Z) == pytest.approx((85.0, 56.0, thickness), abs=0.05)
        holes = rpi.mounting_holes()
        assert len(holes) == 4
        xs = sorted({round(x, 3) for x, _ in holes})
        ys = sorted({round(y, 3) for _, y in holes})
        assert xs == [-39.0, 19.0]  # -42.5 + 3.5 = -39.0; -39.0 + 58.0 = 19.0
        assert ys == [-24.5, 24.5]


def test_esp32_devkitc_caliper_flag_and_envelope():
    esp = comp.all_components()["esp32_devkitc"]
    assert esp.VERIFY_WITH_CALIPER is True
    bb = esp.body().bounding_box()
    assert (bb.size.X, bb.size.Y, bb.size.Z) == pytest.approx((54.4, 27.9, 1.6), abs=0.05)


def test_leds_tactiles_encoder_servo_nema17_cell18650():
    mods = comp.all_components()

    bb_l3 = mods["led_3mm"].body().bounding_box()
    assert (bb_l3.size.X, bb_l3.size.Y, bb_l3.size.Z) == pytest.approx((3.8, 3.8, 5.2), abs=0.05)

    bb_l5 = mods["led_5mm"].body().bounding_box()
    assert (bb_l5.size.X, bb_l5.size.Y, bb_l5.size.Z) == pytest.approx((5.8, 5.8, 8.6), abs=0.05)

    bb_t6 = mods["tactile_6x6"].body().bounding_box()
    assert (bb_t6.size.X, bb_t6.size.Y, bb_t6.size.Z) == pytest.approx((6.0, 6.0, 4.3), abs=0.05)

    bb_t12 = mods["tactile_12x12"].body().bounding_box()
    assert (bb_t12.size.X, bb_t12.size.Y, bb_t12.size.Z) == pytest.approx((12.0, 12.0, 7.3), abs=0.05)

    ec11 = mods["rotary_encoder_ec11"]
    bb_ec11 = ec11.body().bounding_box()
    assert (bb_ec11.size.X, bb_ec11.size.Y, bb_ec11.size.Z) == pytest.approx((12.0, 12.5, 26.0), abs=0.05)
    assert "panel_bushing" in ec11.keepouts()

    sg90 = mods["servo_sg90"]
    bb_sg = sg90.body().bounding_box()
    assert (bb_sg.size.X, bb_sg.size.Y, bb_sg.size.Z) == pytest.approx((32.2, 11.8, 22.7), abs=0.05)
    assert sg90.mounting_holes() == [(-13.75, 0.0), (13.75, 0.0)]

    nema = mods["nema17"]
    bb_nema = nema.body().bounding_box()
    assert (bb_nema.size.X, bb_nema.size.Y) == pytest.approx((42.3, 42.3), abs=0.05)
    assert len(nema.mounting_holes()) == 4
    assert "pilot_boss" in nema.keepouts()

    cell = mods["cell_18650"]
    bb_cell = cell.body().bounding_box()
    assert (bb_cell.size.X, bb_cell.size.Y, bb_cell.size.Z) == pytest.approx((18.3, 18.3, 65.0), abs=0.05)


def test_summary_rows_and_print_catalog_compact(capsys: pytest.CaptureFixture[str]):
    rows = comp.summary_rows()
    slugs = [r[0] for r in rows]
    assert slugs == sorted(slugs)
    assert EXPECTED_SLUGS.issubset(slugs)

    by_slug = {r[0]: r for r in rows}
    _, name, compact_dims, verify = by_slug["esp32_devkitc"]
    assert name == "ESP32-DevKitC V4"
    assert "54.4" in compact_dims
    assert verify is True

    assert comp.print_catalog(compact=True) == 0
    out = capsys.readouterr().out.strip().splitlines()
    assert len(out) == len(rows)
    assert any("esp32_devkitc:" in line and "[verify with caliper]" in line for line in out)

    assert comp.print_catalog(compact=False) == 0
    full_out = capsys.readouterr().out
    assert "PCB_L" in full_out


def test_validate_catches_invalid_optional_hooks():
    bad = ModuleType("forge.components._bad_test")
    bad.NAME = "Bad Test"
    bad.LEN = Dim(10.0, "standard: TEST-1")
    bad.VERIFY_WITH_CALIPER = "yes"  # not a bool
    bad.mounting_holes = lambda: [(1.0, 2.0, 3.0)]  # not a 2-tuple
    bad.keepouts = lambda: {"k": "not-a-part"}  # not a Part

    problems = comp.validate(bad)
    assert any("VERIFY_WITH_CALIPER" in p for p in problems)
    assert any("mounting_holes" in p for p in problems)
    assert any("keepouts" in p for p in problems)


def test_unified_catalog_cli_text_and_json(capsys: pytest.CaptureFixture[str]):
    import json
    from forge.cli import print_unified_catalog

    assert print_unified_catalog(as_json=False) == 0
    text = capsys.readouterr().out
    assert "Standards (import from `forge.standards`):" in text
    assert "Components (import from `forge.components.<slug>`):" in text
    assert "M3" in text
    assert "raspberry_pi_pico" in text

    assert print_unified_catalog(as_json=True) == 0
    payload = json.loads(capsys.readouterr().out)
    assert payload["problems"] == []
    assert any(row["name"] == "M3" for row in payload["standards"])
    assert any(row["slug"] == "nema17" and row["verify_with_caliper"] is True for row in payload["components"])
    assert any(row["slug"] == "rotary_encoder_ec11" and row["verify_with_caliper"] is True for row in payload["components"])
