# FDM Design Patterns

Solved, repeatable mechanical patterns for 0.4 mm nozzle / 0.20 mm layer FDM parts. Prefer Forge built-ins (`forge.mechanisms`, `forge.styles`, `forge.standards`) before authoring custom geometry.

## 1. PCB Mounting

Choose the mounting method by board load, serviceability, and available mounting holes:

| Pattern | When to use | Key rules |
| --- | --- | --- |
| **Standoff + screw / heat-set insert** | Serviceable builds, heavy boards, or PCBs with frequent USB/plug insertion force | Use `forge.mechanisms.pcb_standoff()` + `heatset_boss()`. Prefer M2, M2.5, or M3 hardware (`forge.standards`). Add a bottom-side clearance of ≥ 2.5 mm for through-hole solder pins. |
| **Snap-clip / slide rail** | Light PCBs, fast tool-free assembly, low plug force | Print flexible clip arms in the **XY plane** (never across Z layers). Add a rigid backstop rib behind any edge-mounted USB/DC connector so insertion force loads solid plastic, not the clip. |
| **Sandwich clamp (shell + lid)** | Tiny or hole-less breakout modules | Rest PCB perimeter on ≥ 1.2 mm bottom ledges; pin the top face with lid ribs. Leave 0.0–0.1 mm nominal gap (or 0.5–1.0 mm with a compressible foam pad) over bare PCB zones only. |

**Keepout margins:**
- Keep ≥ 1.0–1.5 mm radial clearance around mounting holes for screw heads and boss ODs (check both top and bottom traces/SMD components).
- Verify plugged-in connector clearance and edge overhang before locking boss positions.

## 2. Two-Part Enclosures

- **Lip & groove alignment step:**
  - Radial clearance: **0.20 mm per side** (0.40 mm total width difference).
  - Overlap height: 1.5–2.5 mm; lip wall thickness ≥ 1.0–1.2 mm (avoid single-perimeter lips).
  - Add a 0.4 mm × 45° lead-in chamfer on the mating lip for smooth closure.
- **Screw boss placement:**
  - Place bosses in corners or symmetrically near high-load edges (connectors, mounts).
  - Keep ≥ 1.2–1.6 mm minimum radial wall around brass heat-set inserts (`forge.mechanisms.heatset_boss()`); tie tall bosses into the outer shell with gussets/ribs.
  - Counterbore/countersink screw heads on the outer face so the enclosure sits flat (`forge.standards` screw head sizes).
- **Snap-fit cantilevers:**
  - **MUST print in the XY plane** so bending stress runs along continuous perimeters — **never across Z layer lines** (delaminates on first snap).
  - Use `forge.mechanisms.snap_cantilever()` and check `cantilever_strain()` against material yield limits (PLA ≈ 2%, PETG ≈ 3–4%).
  - Taper beam thickness toward the tip, add a ≥ 0.8 mm root fillet, and use a 30–45° lead-in ramp with a 60–90° retention undercut.

## 3. Interfaces & Relief

- **Cable strain relief:**
  - *Zig-zag labyrinth:* 2–3 alternating ribs pinching the cable jacket by 0.3–0.5 mm; maintain minimum bend radius ≥ 3× cable OD and chamfer the exit edge so the jacket cannot chafe.
  - *Grommet / zip-tie pinch:* internal boss with a 3.5–4.5 mm slot for a standard cable tie, or a split rubber grommet seat clamped between shell and lid.
- **Ventilation slots:**
  - Use vertical slots or 45° teardrop/diamond vents (`forge.styles.grille()`) — no horizontal bridges or overhangs steeper than 45°.
  - Minimum slot width ≥ 1.6 mm; solid web between slots ≥ 1.2 mm. Place intake low and exhaust high for passive convection.
- **Button plungers & LED light pipes:**
  - *Button plungers:* use `forge.mechanisms.button_plunger()` with a captive rear flange, 0.20–0.25 mm radial clearance in the housing bore, and 0.3–0.5 mm pre-travel/clearance above the tactile switch dome.
  - *LED light pipes:* use `forge.mechanisms.light_pipe_channel()` sized for Ø1.75 mm clear filament or Ø3 mm acrylic rod; surround the SMD LED with an opaque internal baffle wall to stop light bleed into neighboring indicators.

## 4. Moving Mechanisms

- **Print-in-place hinge:**
  - Radial and axial clearance: **0.30–0.40 mm** (start at 0.35 mm for 0.4 mm nozzle / 0.20 mm layers).
  - Minimum knuckle OD ≥ 6 mm, pin Ø ≥ 3 mm, with 45° chamfered knuckle transitions so the hinge prints support-free.
- **Pinned hinge (M2/M3 screw or 1.75 mm filament pin):**
  - Stronger and cleaner than print-in-place for heavy or frequently opened lids.
  - For a **1.75 mm filament pin**, print a Ø2.0–2.1 mm bore (vertical, or `teardrop_hole()` if horizontal) and mushroom both filament ends with a warm soldering tip or flat iron.
  - For an **M2/M3 screw pin**, size one leaf as a clearance bore and the mating leaf as self-tapping or heat-set threaded.
- **Sliding dovetail lid:**
  - Use 45° or 60° dovetail rails (self-supporting without supports).
  - Clearance: **0.20–0.25 mm per mating face**.
  - Include a rigid end stop and a small compliant detent bump (0.3–0.5 mm interference on a slotted spring tab) so the lid stays closed without sliding open.
