"""Ensure release manifests, README.md, and skills/forge/SKILL.md stay in sync."""

from __future__ import annotations

import importlib.util
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent


def _load_release_check():
    spec = importlib.util.spec_from_file_location(
        "release_check", REPO_ROOT / "scripts/release_check.py"
    )
    assert spec and spec.loader
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def test_release_manifests_and_docs_in_sync():
    rc = _load_release_check()
    errors = rc.run_all_checks(REPO_ROOT)
    assert errors == [], "Release sync checks failed:\n- " + "\n- ".join(errors)
