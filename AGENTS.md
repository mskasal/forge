# AGENTS.md — Forge

Cross-agent repository instructions (Claude Code, Antigravity, Gemini CLI, OpenAI Codex, Cursor).
- **Installing / setting up Forge:** Follow `SETUP.md` — ask the user which optional modules they want (printer/slicer, local vs. Pi/Docker Hub, remote preview, Apple TV) before installing or configuring anything. Never assume Bambu hardware, a Raspberry Pi, remote access, or Apple TV.
- **Designing 3D-printable parts in any project:** Load the open-standard skill at `skills/forge/SKILL.md`.

## Architecture
- **`src/forge/`** (workstation, ~500 MB RAM): Build123d CAD toolkit, `check`, `layout`, `assembly` (`assembly.json` v2 Anatomy mode), `validate` (`print_scan`), `mechanisms`, `styles`, `standards`, `components` (`forge catalog`), `revisions` (`wait-revision`), STEP→GLB/(USDZ) conversion, optional slicers (`slicers/bambu.py`, `slicers/orca.py`), Hub client (incl. `forge delete`), local `forge serve`.
- **`hub/`** (always-on Hub, ~40 MB RAM): Lightweight FastAPI server, locally bundled offline Three.js preview (360° Anatomy / Print Plate, live mechanisms, `Dark`/`Blueprint`/`Paper` themes, video capture), LAN-only revision queue & `DELETE` endpoints, multi-printer registry (`printers/bambu_lan.py` with `guard()`). **Hard invariant: `hub/` must NEVER import `forge`, `build123d`, `OCCT`, or `scipy`.**
- **`deploy/remote/`**: Optional read-only remote preview configs (Cloudflare Tunnel + Caddy + oauth2-proxy).
- **`skills/forge/`**: Open Agent Skills package (`SKILL.md`, `references/` incl. `design-patterns.md` & `measurement-guide.md`, `templates/`, `examples/`).
- **`clients/appletv/`**: Standalone `Forge` tvOS app (XcodeGen + Swift 6 + RealityKit, `Inspect | Printers` tabs, Anatomy mode, right-edge full-screen drawer, `Dark`/`Blueprint`/`Paper` themes).

## Non-negotiable rules
1. **Never guess real-object dimensions.** Cite caliper measurements, manufacturer datasheets, or immutable standards (`forge.dim.Dim`).
2. **Never start a print autonomously.** Prints require explicit owner confirmation (Web/Apple TV UI or single-use `forge print --code`).
3. **Never weaken `hub/printers/bambu_lan.py` `guard()` or `check_3mf()`.** Only `pushall` and approved `project_file` reach the printer, and target model/nozzle/temperature bounds must match.
4. **Never expose write/delete/print/print-code/revision endpoints remotely.** Remote preview is strictly `GET`-only with the read-only `web` token (`model.glb` and `assembly.json` allowed; `DELETE`, `/revisions`, and `/print` always `403`).
5. **Run both test suites and release sync check before committing:**
   - `.venv/bin/pytest tests/`
   - `.venv/bin/pytest hub/tests/`
   - `.venv/bin/python scripts/release_check.py`

## Release & Post-Merge Workflow
After feature or fix PRs are merged into `main`, do **not** leave user-facing changes unreleased:
1. Check unreleased commits since the last tag: `.venv/bin/python scripts/release_check.py`.
2. Decide the SemVer bump (`PATCH` for fixes, `MINOR` for new features/modes, `MAJOR` for breaking changes) and update all three manifests together:
   - `pyproject.toml` (`project.version`)
   - `src/forge/__init__.py` (`__version__`)
   - `plugin.json` (`version`, `description`, `suggestedPrompts`)
3. Sync docs and agent skills so they never trail behind a release:
   - Update `README.md` highlights and examples for any new/changed features or removed tools.
   - Update `skills/forge/SKILL.md` and `skills/forge/references/` for any new CLI commands, modules, or workflow rules.
4. Run `.venv/bin/python scripts/release_check.py` plus both pytest suites (`tests/` and `hub/tests/`).
5. Open a release PR, review diff + CI, merge into `main`, then verify `.venv/bin/python scripts/release_check.py --require-clean` on `main`.
6. Tag and publish the GitHub release (`git tag -a vX.Y.Z -m "Forge vX.Y.Z" && git push origin vX.Y.Z`, then `gh release create vX.Y.Z --title "Forge vX.Y.Z" --notes "..."`). See `CONTRIBUTING.md` for full release details.
