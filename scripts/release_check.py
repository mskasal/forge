#!/usr/bin/env python3
"""Verify release readiness and prevent README, skill, and metadata drift.

Run before every release (and automatically in CI & pytest):
    .venv/bin/python scripts/release_check.py
    .venv/bin/python scripts/release_check.py --require-clean
"""

from __future__ import annotations

import argparse
import ast
import json
import re
import subprocess
import sys
import tomllib
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent

SEMVER_RE = re.compile(r"^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$")

# Core CAD helper modules that must stay documented in skills/forge/SKILL.md.
CORE_SKILL_MODULES = (
    "forge.styles",
    "forge.layout",
    "forge.assembly",
    "forge.validate",
    "forge.mechanisms",
    "forge.standards",
    "forge.components",
)

# Removed features that must not reappear in user/agent-facing docs or manifests.
REMOVED_PATTERNS = (
    (re.compile(r"\bforge render\b", re.IGNORECASE), "removed `forge render` CLI command"),
    (re.compile(r"headless\s+blender", re.IGNORECASE), "removed headless Blender renderer"),
)

DOCS_CHECKED_FOR_STALE = (
    "README.md",
    "plugin.json",
    "AGENTS.md",
    "CONTRIBUTING.md",
    "skills/forge/SKILL.md",
)


def _read_versions(root: Path = REPO_ROOT) -> dict[str, str]:
    pyproject = tomllib.loads((root / "pyproject.toml").read_text(encoding="utf-8"))
    init_text = (root / "src/forge/__init__.py").read_text(encoding="utf-8")
    m = re.search(r'^__version__\s*=\s*"([^"]+)"', init_text, re.MULTILINE)
    plugin = json.loads((root / "plugin.json").read_text(encoding="utf-8"))
    return {
        "pyproject.toml": str(pyproject["project"]["version"]),
        "src/forge/__init__.py": m.group(1) if m else "",
        "plugin.json": str(plugin.get("version", "")),
    }


def _cli_subcommands(root: Path = REPO_ROOT) -> list[str]:
    tree = ast.parse((root / "src/forge/cli.py").read_text(encoding="utf-8"))
    cmds: list[str] = []
    for node in ast.walk(tree):
        if (
            isinstance(node, ast.Call)
            and isinstance(node.func, ast.Attribute)
            and node.func.attr == "add_parser"
            and node.args
            and isinstance(node.args[0], ast.Constant)
            and isinstance(node.args[0].value, str)
        ):
            cmds.append(node.args[0].value)
    return sorted(set(cmds))


def check_versions(root: Path = REPO_ROOT) -> list[str]:
    errors: list[str] = []
    versions = _read_versions(root)
    unique = set(versions.values())
    if len(unique) != 1 or "" in unique:
        detail = ", ".join(f"{k}={v!r}" for k, v in versions.items())
        errors.append(f"Version mismatch across manifests: {detail}")
    else:
        ver = next(iter(unique))
        if not SEMVER_RE.match(ver):
            errors.append(f"Version {ver!r} is not valid SemVer (expected X.Y.Z)")
    return errors


def check_cli_docs(root: Path = REPO_ROOT) -> list[str]:
    errors: list[str] = []
    corpus = "\n".join(
        (root / rel).read_text(encoding="utf-8")
        for rel in ("README.md", "SETUP.md", "skills/forge/SKILL.md")
        if (root / rel).is_file()
    )
    for cmd in _cli_subcommands(root):
        if not re.search(rf"\bforge\s+{re.escape(cmd)}\b", corpus):
            errors.append(
                f"CLI subcommand `forge {cmd}` is missing from README.md, SETUP.md, and skills/forge/SKILL.md"
            )
    return errors


def check_skill_sync(root: Path = REPO_ROOT) -> list[str]:
    errors: list[str] = []
    skill_dir = root / "skills/forge"
    skill_md = (skill_dir / "SKILL.md").read_text(encoding="utf-8")

    # 1. Core forge.* modules documented in SKILL.md
    for mod in CORE_SKILL_MODULES:
        if mod not in skill_md:
            errors.append(f"Core module `{mod}` is not documented in skills/forge/SKILL.md")

    # 2. Every reference file under skills/forge/references/*.md is linked from SKILL.md
    refs_dir = skill_dir / "references"
    for ref in sorted(refs_dir.glob("*.md")):
        rel = f"references/{ref.name}"
        if rel not in skill_md:
            errors.append(f"Reference doc `skills/forge/{rel}` is not linked in skills/forge/SKILL.md")

    # 3. Every relative markdown link in SKILL.md resolves to a real file
    for target in re.findall(r"\]\((references/[^)#]+)\)", skill_md):
        if not (skill_dir / target).is_file():
            errors.append(f"Broken reference link in skills/forge/SKILL.md: {target}")

    return errors


def check_stale_references(root: Path = REPO_ROOT) -> list[str]:
    errors: list[str] = []
    for rel in DOCS_CHECKED_FOR_STALE:
        path = root / rel
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8")
        for pattern, label in REMOVED_PATTERNS:
            if pattern.search(text):
                errors.append(f"{rel} still mentions {label}")
    return errors


def unreleased_commits(root: Path = REPO_ROOT) -> tuple[str | None, list[str]]:
    """Return (latest_tag, commits_since_tag) if git metadata is available."""
    try:
        tag = subprocess.check_output(
            ["git", "describe", "--tags", "--abbrev=0"],
            cwd=root,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return None, []
    try:
        out = subprocess.check_output(
            ["git", "log", f"{tag}..HEAD", "--oneline"],
            cwd=root,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return tag, []
    return tag, [line for line in out.splitlines() if line]


def run_all_checks(root: Path = REPO_ROOT) -> list[str]:
    return (
        check_versions(root)
        + check_cli_docs(root)
        + check_skill_sync(root)
        + check_stale_references(root)
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Check Forge release readiness and docs/skills sync.")
    parser.add_argument(
        "--require-clean",
        action="store_true",
        help="Fail if the git working tree has uncommitted changes (use right before tagging).",
    )
    args = parser.parse_args(argv)

    versions = _read_versions()
    errors = run_all_checks()

    if args.require_clean:
        status = subprocess.check_output(
            ["git", "status", "--porcelain"],
            cwd=REPO_ROOT,
            text=True,
        ).strip()
        if status:
            errors.append("Git working tree is not clean (commit or stash changes before tagging)")

    ver = versions.get("pyproject.toml", "?")
    print(f"Forge release check (version {ver})")
    if errors:
        for err in errors:
            print(f"  ✗ {err}")
        return 1

    print("  ✓ Version parity: pyproject.toml, src/forge/__init__.py, plugin.json")
    print(f"  ✓ CLI subcommands documented ({len(_cli_subcommands())} commands)")
    print("  ✓ skills/forge/SKILL.md modules & references in sync")
    print("  ✓ No stale references to removed features")

    tag, commits = unreleased_commits()
    if tag and commits:
        print(f"\nCommits since {tag} ({len(commits)}):")
        for line in commits[:15]:
            print(f"  · {line}")
        if len(commits) > 15:
            print(f"  · ... and {len(commits) - 15} more")
        print("Reminder: verify README.md highlights and skills/forge/SKILL.md reflect these changes before tagging.")
    elif tag:
        print(f"  ✓ HEAD matches latest tag ({tag})")

    return 0


if __name__ == "__main__":
    sys.exit(main())
