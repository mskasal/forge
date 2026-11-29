"""Tests for forge.assembly (`assembly.json`, GLB node matching) and forge.revisions."""

from __future__ import annotations

import io
import json
import struct
from pathlib import Path

import pytest
from build123d import Box, Pos, export_step

from forge import assembly, convert, revisions


def _glb_node_names(glb_path: Path) -> set[str]:
    data = glb_path.read_bytes()
    chunk_len = struct.unpack_from("<I", data, 12)[0]
    gltf = json.loads(data[20 : 20 + chunk_len])
    return {n["name"] for n in gltf.get("nodes", []) if "name" in n}


def test_auto_assembly_and_glb_node_name_matching(tmp_path):
    body = Box(40, 30, 15)
    lid = Pos(0, 0, 16) * Box(40, 30, 4)
    export_step(body, str(tmp_path / "body.step"))
    export_step(lid, str(tmp_path / "lid.step"))

    out = convert.convert(tmp_path)
    names = {p.name for p in out}
    assert "model.glb" in names
    assert "assembly.json" in names

    spec = json.loads((tmp_path / "assembly.json").read_text(encoding="utf-8"))
    assert spec["version"] == 1
    assert spec["up_axis"] == "Z"
    assert [s["part"] for s in spec["steps"]] == ["body", "lid"]

    # Bottom part stays anchored, upper part lifts along +Z
    assert spec["steps"][0]["slide_mm"] == [0.0, 0.0, 0.0]
    assert spec["steps"][1]["slide_mm"][2] > 0

    # Both parts have plate transforms placing them on Z=0
    for step in spec["steps"]:
        assert "plate" in step
        assert len(step["plate"]["translate_mm"]) == 3
        assert len(step["plate"]["rot_deg"]) == 3

    # Every assembly step part name must exist as a named node inside model.glb
    glb_nodes = _glb_node_names(tmp_path / "model.glb")
    for step in spec["steps"]:
        assert step["part"] in glb_nodes


def test_explicit_write_assembly_preserves_custom_hinge_and_fills_plate(tmp_path):
    body = Box(50, 40, 20)
    lid = Pos(0, 0, 22) * Box(50, 40, 4)
    path = assembly.write_assembly(
        tmp_path,
        [
            assembly.AssemblyStep(part="body", step=1, label="Main body"),
            assembly.AssemblyStep(
                part="lid",
                step=2,
                label="Hinged lid",
                rotate_deg=(0.0, -90.0, 0.0),
                pivot_mm=(-25.0, 0.0, 20.0),
            ),
        ],
        parts={"body": body, "lid": lid},
        plate_rotations={"lid": (180.0, 0.0, 0.0)},
    )
    spec = json.loads(path.read_text(encoding="utf-8"))
    assert spec["steps"][1]["rotate_deg"] == [0.0, -90.0, 0.0]
    assert spec["steps"][1]["pivot_mm"] == [-25.0, 0.0, 20.0]
    assert spec["steps"][1]["plate"]["rot_deg"] == [180.0, 0.0, 0.0]

    # ensure_assembly must preserve author-written assembly.json
    kept = assembly.ensure_assembly(tmp_path, [("body", body), ("lid", lid)])
    assert kept == path
    assert json.loads(kept.read_text(encoding="utf-8"))["steps"][1]["label"] == "Hinged lid"


def test_assembly_step_optional_note_and_fit_badge():
    plain = assembly.AssemblyStep(part="body", step=1).to_dict()
    assert "note" not in plain
    assert "fit_badge" not in plain

    annotated = assembly.AssemblyStep(
        part="lid",
        step=2,
        note="Snap-fit front lip after seating hinge pin",
        fit_badge="0.2 mm snap",
    ).to_dict()
    assert annotated["note"] == "Snap-fit front lip after seating hinge pin"
    assert annotated["fit_badge"] == "0.2 mm snap"


def test_mechanism_control_serialization_and_defaults():
    rot = assembly.MechanismControl(
        id="lid_hinge",
        label="Lid Hinge",
        part="lid",
        kind="rotate",
        axis=(0.0, -2.0, 0.0),
        pivot_mm=(-25.0, 0.0, 20.0),
        min=0.0,
        max=110.0,
        default=15.0,
        note="Clears USB-C plug at 90°",
    )
    d = rot.to_dict()
    assert d == {
        "id": "lid_hinge",
        "label": "Lid Hinge",
        "part": "lid",
        "kind": "rotate",
        "axis": [0.0, -1.0, 0.0],
        "pivot_mm": [-25.0, 0.0, 20.0],
        "min": 0.0,
        "max": 110.0,
        "default": 15.0,
        "unit": "°",
        "note": "Clears USB-C plug at 90°",
    }

    slide = assembly.MechanismControl(
        id="tray_slide",
        label="Battery Tray",
        part="tray",
        kind="slide",
        axis=(1.0, 1.0, 0.0),
        min=0.0,
        max=30.0,
        default=0.0,
    )
    sd = slide.to_dict()
    assert sd["unit"] == "mm"
    assert sd["axis"] == [0.7071, 0.7071, 0.0]
    assert "note" not in sd

    custom_unit = assembly.MechanismControl(
        id="dial",
        label="Dial",
        part="knob",
        kind="rotate",
        unit="deg",
    )
    assert custom_unit.to_dict()["unit"] == "deg"


@pytest.mark.parametrize(
    "kwargs,match",
    [
        ({"id": "", "label": "X", "part": "lid"}, "id"),
        ({"id": "   ", "label": "X", "part": "lid"}, "id"),
        ({"id": "c1", "label": "X", "part": ""}, "part"),
        ({"id": "c1", "label": "X", "part": "lid", "kind": "twist"}, "kind"),
        ({"id": "c1", "label": "X", "part": "lid", "axis": (0.0, 0.0, 0.0)}, "non-zero"),
        ({"id": "c1", "label": "X", "part": "lid", "min": 10.0, "max": 10.0, "default": 10.0}, "max"),
        ({"id": "c1", "label": "X", "part": "lid", "min": 20.0, "max": 10.0, "default": 15.0}, "max"),
        ({"id": "c1", "label": "X", "part": "lid", "min": 0.0, "max": 90.0, "default": -1.0}, "default"),
        ({"id": "c1", "label": "X", "part": "lid", "min": 0.0, "max": 90.0, "default": 95.0}, "default"),
    ],
)
def test_mechanism_control_validation_errors(kwargs, match):
    with pytest.raises(ValueError, match=match):
        assembly.MechanismControl(**kwargs)


def test_anatomy_readout_serialization():
    r1 = assembly.AnatomyReadout(label="Wall thickness", value="2.4 mm").to_dict()
    assert r1 == {"label": "Wall thickness", "value": "2.4 mm"}

    r2 = assembly.AnatomyReadout(
        label="Hinge clearance",
        value="0.30 mm",
        detail="Tested for 0.4 mm nozzle PLA",
    ).to_dict()
    assert r2 == {
        "label": "Hinge clearance",
        "value": "0.30 mm",
        "detail": "Tested for 0.4 mm nozzle PLA",
    }


def test_write_assembly_v2_with_controls_and_readouts(tmp_path):
    body = Box(50, 40, 20)
    lid = Pos(0, 0, 22) * Box(50, 40, 4)
    path = assembly.write_assembly(
        tmp_path,
        [
            assembly.AssemblyStep(part="body", step=1, label="Main body", fit_badge="0.2 mm"),
            assembly.AssemblyStep(
                part="lid",
                step=2,
                label="Hinged lid",
                rotate_deg=(0.0, -90.0, 0.0),
                pivot_mm=(-25.0, 0.0, 20.0),
                note="Drops onto rear pin",
            ),
        ],
        parts={"body": body, "lid": lid},
        controls=[
            assembly.MechanismControl(
                id="lid_open",
                label="Open Lid",
                part="lid",
                kind="rotate",
                axis=(0.0, -1.0, 0.0),
                pivot_mm=(-25.0, 0.0, 20.0),
                min=0.0,
                max=120.0,
                default=0.0,
            ),
            {
                "id": "body_lift",
                "label": "Body Lift",
                "part": "body",
                "kind": "slide",
                "axis": [0.0, 0.0, 1.0],
                "pivot_mm": [0.0, 0.0, 0.0],
                "min": 0.0,
                "max": 10.0,
                "default": 0.0,
                "unit": "mm",
            },
        ],
        readouts=[
            assembly.AnatomyReadout(label="Outer size", value="50 × 40 × 24 mm"),
            {"label": "Material", "value": "PLA", "detail": "0.2 mm layer"},
        ],
    )
    spec = json.loads(path.read_text(encoding="utf-8"))
    assert spec["version"] == 2
    assert spec["units"] == "mm"
    assert spec["up_axis"] == "Z"
    assert len(spec["plate_mm"]) == 3
    assert spec["steps"][0]["fit_badge"] == "0.2 mm"
    assert "note" not in spec["steps"][0]
    assert spec["steps"][1]["note"] == "Drops onto rear pin"
    assert len(spec["controls"]) == 2
    assert spec["controls"][0]["id"] == "lid_open"
    assert spec["controls"][0]["unit"] == "°"
    assert spec["controls"][1]["id"] == "body_lift"
    assert len(spec["readouts"]) == 2
    assert spec["readouts"][0] == {"label": "Outer size", "value": "50 × 40 × 24 mm"}
    assert spec["readouts"][1]["detail"] == "0.2 mm layer"


def test_write_assembly_v2_omits_optional_sections_and_rejects_unknown_control_part(tmp_path):
    path = assembly.write_assembly(
        tmp_path,
        [assembly.AssemblyStep(part="body", step=1)],
    )
    spec = json.loads(path.read_text(encoding="utf-8"))
    assert spec["version"] == 2
    assert "controls" not in spec
    assert "readouts" not in spec

    with pytest.raises(ValueError, match="unknown part 'ghost'"):
        assembly.write_assembly(
            tmp_path,
            [assembly.AssemblyStep(part="body", step=1)],
            controls=[
                assembly.MechanismControl(id="c1", label="Ghost", part="ghost"),
            ],
        )

    with pytest.raises(ValueError, match="unknown part 'missing'"):
        assembly.write_assembly(
            tmp_path,
            [assembly.AssemblyStep(part="body", step=1)],
            controls=[{"id": "c2", "label": "Missing", "part": "missing"}],
        )

    with pytest.raises(ValueError, match="Duplicate MechanismControl id"):
        assembly.write_assembly(
            tmp_path,
            [assembly.AssemblyStep(part="body", step=1)],
            controls=[
                assembly.MechanismControl(id="dup", label="First", part="body"),
                assembly.MechanismControl(id="dup", label="Second", part="body"),
            ],
        )

    with pytest.raises(ValueError, match="kind must be"):
        assembly.write_assembly(
            tmp_path,
            [assembly.AssemblyStep(part="body", step=1)],
            controls=[{"id": "bad", "label": "Bad", "part": "body", "kind": "spin"}],
        )


def test_wait_revision_claims_oldest_queued_item(monkeypatch):
    calls: list[tuple[str, str, dict | None]] = []

    def fake_request(method: str, path: str, body=None, ctype=None):
        payload = json.loads(body.decode()) if body else None
        calls.append((method, path, payload))
        if method == "GET" and path == "/projects/case/revisions":
            return {
                "project": "case",
                "session_connected": False,
                "revisions": [
                    {"id": "rev2", "project": "case", "prompt": "newer", "status": "queued"},
                    {"id": "rev1", "project": "case", "prompt": "older", "status": "queued"},
                ],
            }
        if method == "POST" and path == "/projects/case/revisions/rev1/status":
            return {"id": "rev1", "project": "case", "prompt": "older", "status": "running"}
        raise AssertionError(f"Unexpected call: {method} {path}")

    monkeypatch.setattr(revisions.hub, "_request", fake_request)
    rev = revisions.wait_revision("Case")
    assert rev["id"] == "rev1"
    assert rev["status"] == "running"
    assert calls[-1][2] == {"status": "running", "note": ""}


def test_wait_revision_receives_live_sse_event(monkeypatch):
    def fake_request(method: str, path: str, body=None, ctype=None):
        if method == "GET":
            return {"project": "case", "session_connected": False, "revisions": []}
        if method == "POST" and path == "/projects/case/revisions/abc123/status":
            return {"id": "abc123", "project": "case", "prompt": "thicker lid", "status": "running"}
        raise AssertionError(f"Unexpected call: {method} {path}")

    sse_payload = (
        b": connected\n\n"
        b'data: {"type": "revision", "revision": {"id": "abc123", "project": "case", "prompt": "thicker lid"}}\n\n'
    )

    class FakeResp(io.BytesIO):
        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

    monkeypatch.setattr(revisions.hub, "_request", fake_request)
    monkeypatch.setattr(revisions.hub, "_hub_creds", lambda: ("http://127.0.0.1:8590", "tok"))
    monkeypatch.setattr(revisions.urllib.request, "urlopen", lambda req, timeout=None: FakeResp(sse_payload))

    rev = revisions.wait_revision("case", timeout=5.0)
    assert rev["id"] == "abc123"
    assert rev["prompt"] == "thicker lid"


def test_hub_bulk_delete_projects_globs_dry_run_and_versions(monkeypatch):
    from forge import hub

    calls: list[tuple[str, str]] = []
    projects = [
        {"name": "test-a", "latest": 2, "versions": 2},
        {"name": "test-b", "latest": 1, "versions": 1},
        {"name": "prod-box", "latest": 3, "versions": 3},
    ]

    def fake_request(method: str, path: str, body=None, ctype=None):
        calls.append((method, path))
        if method == "GET" and path == "/projects":
            return projects
        if method == "DELETE" and path.startswith("/projects/"):
            return {"deleted": True, "versions_removed": 1, "version": 1}
        raise AssertionError(f"Unexpected call: {method} {path}")

    monkeypatch.setattr(hub, "_request", fake_request)

    # Dry run does not send DELETE
    assert hub.delete_projects(["test-*"], dry_run=True) == []
    assert all(m == "GET" for m, _ in calls)

    # Glob bulk delete with yes=True deletes test-a and test-b, never prod-box
    calls.clear()
    res = hub.delete_projects(["test-*"], yes=True)
    assert len(res) == 2
    assert ("DELETE", "/projects/test-a") in calls
    assert ("DELETE", "/projects/test-b") in calls
    assert ("DELETE", "/projects/prod-box") not in calls

    # Specific versions on a single project
    calls.clear()
    res_v = hub.delete_projects(["prod-box"], versions=["v1", "2"], yes=True)
    assert len(res_v) == 2
    assert ("DELETE", "/projects/prod-box/versions/1") in calls
    assert ("DELETE", "/projects/prod-box/versions/2") in calls

    # --version with multiple matched projects is rejected
    with pytest.raises(SystemExit):
        hub.delete_projects(["test-*"], versions=["1"], yes=True)
