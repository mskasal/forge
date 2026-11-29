"""Shared real-component dimensional library.

Each component is a module under `forge.components.<slug>` containing source-tracked
`Dim` constants and an optional `body() -> Part` envelope resting on Z=0, centred in XY.
Optional helpers:
- `CATEGORY: str` — component category (e.g. "board", "indicator", "input", "actuator", "power")
- `VERIFY_WITH_CALIPER: bool` — True when clone/variant variation requires physical measurement
- `mounting_holes() -> list[tuple[float, float]]` — XY hole centres relative to body centre
- `keepouts() -> dict[str, Part]` — named clearance volumes relative to body origin

Run `forge components` to list and validate all modules.
"""

from __future__ import annotations

import importlib
import pkgutil
from types import ModuleType

from forge.dim import Dim


def all_components() -> dict[str, ModuleType]:
    mods: dict[str, ModuleType] = {}
    for info in pkgutil.iter_modules(__path__):
        if info.name.startswith("_"):
            continue
        mods[info.name] = importlib.import_module(f"{__name__}.{info.name}")
    return mods


def dims(module: ModuleType) -> dict[str, Dim]:
    return {k: v for k, v in vars(module).items() if k.isupper() and isinstance(v, Dim)}


def validate(module: ModuleType) -> list[str]:
    name = module.__name__.rsplit(".", 1)[-1]
    problems: list[str] = []
    if not isinstance(getattr(module, "NAME", None), str):
        problems.append(f"{name}: NAME is missing")
    if hasattr(module, "CATEGORY") and not isinstance(getattr(module, "CATEGORY"), str):
        problems.append(f"{name}: CATEGORY must be a str")
    if hasattr(module, "VERIFY_WITH_CALIPER") and not isinstance(
        getattr(module, "VERIFY_WITH_CALIPER"), bool
    ):
        problems.append(f"{name}: VERIFY_WITH_CALIPER must be a bool")
    for k, v in vars(module).items():
        if k.isupper() and isinstance(v, (int, float)) and not isinstance(v, (bool, Dim)):
            problems.append(f"{name}.{k} = {v}: unsourced number (use Dim)")
    if not dims(module):
        problems.append(f"{name}: no Dim measurements defined")
    body = getattr(module, "body", None)
    if body is not None:
        try:
            shape = body()
            if not shape.is_valid or len(shape.solids()) != 1:
                problems.append(f"{name}.body(): must return one valid solid")
        except Exception as e:  # noqa: BLE001
            problems.append(f"{name}.body() raised: {e}")

    mounting_holes = getattr(module, "mounting_holes", None)
    if mounting_holes is not None:
        try:
            holes = mounting_holes()
            if not isinstance(holes, list):
                problems.append(f"{name}.mounting_holes(): must return a list")
            else:
                for i, pt in enumerate(holes):
                    if (
                        not isinstance(pt, tuple)
                        or len(pt) != 2
                        or not all(
                            isinstance(c, (int, float)) and not isinstance(c, bool) for c in pt
                        )
                    ):
                        problems.append(
                            f"{name}.mounting_holes()[{i}]: must be a (float, float) tuple"
                        )
                        break
        except Exception as e:  # noqa: BLE001
            problems.append(f"{name}.mounting_holes() raised: {e}")

    keepouts = getattr(module, "keepouts", None)
    if keepouts is not None:
        try:
            vols = keepouts()
            if not isinstance(vols, dict):
                problems.append(f"{name}.keepouts(): must return a dict[str, Part]")
            else:
                for k, shape in vols.items():
                    if not isinstance(k, str):
                        problems.append(f"{name}.keepouts(): keys must be str")
                        break
                    if (
                        not hasattr(shape, "is_valid")
                        or not hasattr(shape, "solids")
                        or not shape.is_valid
                        or len(shape.solids()) != 1
                    ):
                        problems.append(
                            f"{name}.keepouts()[{k!r}]: must be one valid Part solid"
                        )
        except Exception as e:  # noqa: BLE001
            problems.append(f"{name}.keepouts() raised: {e}")

    return problems


def _compact_dims(module: ModuleType) -> str:
    body = getattr(module, "body", None)
    if body is not None:
        try:
            bb = body().bounding_box()
            return f"{bb.size.X:.1f}×{bb.size.Y:.1f}×{bb.size.Z:.1f} mm"
        except Exception:  # noqa: BLE001
            pass
    d = dims(module)
    if not d:
        return "—"
    parts = [f"{k}={float(v):g}" for k, v in list(d.items())[:3]]
    return ", ".join(parts) + " mm"


def summary_rows() -> list[tuple[str, str, str, bool]]:
    """Return compact (slug, NAME, compact_dims, verify_with_caliper) rows sorted by slug."""
    rows: list[tuple[str, str, str, bool]] = []
    for slug, mod in sorted(all_components().items()):
        comp_name = str(getattr(mod, "NAME", "?"))
        compact = _compact_dims(mod)
        verify = bool(getattr(mod, "VERIFY_WITH_CALIPER", False))
        rows.append((slug, comp_name, compact, verify))
    return rows


def print_catalog(compact: bool = False) -> int:
    mods = all_components()
    if not mods:
        print("Component library is empty.")
        return 0
    problems: list[str] = []
    if compact:
        for slug, comp_name, compact_dims, verify in summary_rows():
            flag = " [verify with caliper]" if verify else ""
            print(f"{slug}: {comp_name} — {compact_dims}{flag}")
            problems += validate(mods[slug])
    else:
        for name, mod in sorted(mods.items()):
            print(f"{name}: {getattr(mod, 'NAME', '?')}")
            for k, d in dims(mod).items():
                print(f"    {k} = {float(d)} mm  ({d.source})")
            problems += validate(mod)
    for p in problems:
        print(f"PROBLEM: {p}")
    return 1 if problems else 0
