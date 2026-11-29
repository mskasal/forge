# Contributing to Forge

Thank you for contributing to Forge!

## Development Setup

```bash
./install.sh
.venv/bin/pytest tests/
.venv/bin/pytest hub/tests/
.venv/bin/python scripts/release_check.py
```

## Release Process

Forge follows [Semantic Versioning](https://semver.org/) (`vMAJOR.MINOR.PATCH`). After feature or fix PRs are merged into `main`, cut a release instead of leaving changes unreleased on `main`:

1. **Inspect unreleased changes:** run `.venv/bin/python scripts/release_check.py` to list commits since the latest tag and verify docs/skills parity.
2. **Bump version in all manifests** (keep them identical):
   - `pyproject.toml` (`project.version`)
   - `src/forge/__init__.py` (`__version__`)
   - `plugin.json` (`version`, `description`, `suggestedPrompts`)
3. **Sync `README.md` and `skills/forge/`:** ensure new CLI subcommands, `forge.*` modules, UI modes, and reference guides are reflected in `README.md` and `skills/forge/SKILL.md`, and remove references to deprecated/deleted tools.
4. **Verify everything passes:**
   ```bash
   .venv/bin/pytest tests/
   .venv/bin/pytest hub/tests/
   .venv/bin/python scripts/release_check.py
   ```
5. **Merge via PR:** open a release PR, review the diff and CI status, and merge to `main`.
6. **Tag and publish on GitHub** from clean `main`:
   ```bash
   git checkout main && git pull --ff-only
   .venv/bin/python scripts/release_check.py --require-clean
   git tag -a vX.Y.Z -m "Forge vX.Y.Z"
   git push origin vX.Y.Z
   gh release create vX.Y.Z --title "Forge vX.Y.Z" --generate-notes
   ```

## Architecture Boundaries

- **`src/forge/`** (workstation): Build123d CAD toolkit, validation, slicers, styles, components, CLI.
- **`hub/`** (always-on server): Lightweight FastAPI + web preview + printer registry. **`hub/` must never import `forge`, `build123d`, `OCCT`, or `scipy`** so Raspberry Pi / Docker deployments stay under ~40 MB RAM.
- **Printer safety is non-negotiable:** any printer backend must enforce a strict command allowlist (status + explicitly approved print jobs only) and validate target printer model/nozzle/temperature bounds before dispatching.

## Contributor License Agreement (CLA)

Forge is licensed under **GNU AGPL-3.0**. To keep the option of offering commercial/hosted services or distributing the Apple TV client via the Apple App Store in the future, by submitting a pull request to this repository you agree that:

1. Your contribution is your original work and you have the legal right to submit it.
2. You license your contribution under **AGPL-3.0**, and you additionally grant the project maintainer (Mustafa Samed Kasal) a perpetual, worldwide, non-exclusive, royalty-free, irrevocable license to use, modify, redistribute, and relicense your contribution under alternative open-source or commercial licenses.

## Ownership of Generated Parts

CAD scripts, `params.py`, `SPEC.md`, and exported STEP/STL/3MF/GLB/USDZ files that **you** create using Forge belong 100% to you and are not derivative works of Forge.
