# Measurement Guide

Never guess real-object dimensions. Before asking the user to measure an unbranded, custom, or clone part (not covered by `forge catalog` / `forge.standards` or an official manufacturer datasheet), follow this two-step discipline.

## Step 1 — Tool Discovery

Ask what measuring tool the user has on hand before requesting numbers, because tool accuracy dictates the mechanical fit strategy:

| Tool | Typical accuracy | Fit & design strategy |
| --- | --- | --- |
| **Digital / vernier caliper** | ±0.05 mm | All fit classes supported (press, tight slide, easy slide, loose — see [fdm-and-tolerances.md](fdm-and-tolerances.md)). |
| **Ruler / tape measure** | ±0.5 mm | **No press-fit or tight slide.** Widen clearances to **≥ 0.5–1.0 mm**, or switch to adjustable/compliant clamping (sandwich clamp, slotted screw holes, foam pad, zip-tie/screw retention). Print a 5-min fit coupon first. |
| **3D printer only (no tool)** | — | Print a quick 2D gauge / tolerance coupon (e.g., stepped hole/slot card or 2 mm-thick footprint outline) to verify dimensions before printing the full enclosure. |

## Step 2 — Industry Measurement Procedures

Give plain, explicit instructions so every measurement is repeatable:

1. **Outer dimensions (width, length, thickness):**
   - Measure with the caliper's **outside jaws** at **3 points** (both ends and the middle) to catch draft angle, taper, or bow.
   - Record the **maximum** value for pockets/enclosures so the part cannot bind.
2. **Inner diameters & slot widths:**
   - Use the **inside jaws**, gently centering them to read the true maximum (round bore) or minimum (parallel slot) without flexing plastic walls.
3. **Recess, counterbore, and port depth:**
   - Rest the caliper's flat tail squarely on the reference rim and extend the **depth rod** to the bottom surface.
4. **Hole-to-hole pitch (center-to-center):**
   - **NEVER eyeball hole centers.**
   - Equal-diameter holes (`d`): measure **outer-to-outer** across both holes and subtract one diameter (`pitch = outer_span - d`), or measure **inner-to-inner** and add one diameter (`pitch = inner_span + d`).
   - Unequal-diameter holes (`d1`, `d2`): `pitch = outer_span - (d1 + d2) / 2` or `pitch = inner_span + (d1 + d2) / 2`.
5. **Plugged-in keepouts & component envelope:**
   - Measure USB, DC barrel, audio, or ribbon plugs **while plugged into the board**: record plug overmold width/height, rigid boot length sticking past the PCB edge, and minimum cable bend radius.
   - Measure the **tallest component** above the top PCB face and the **deepest protrusion** (solder pins, SMD parts) below the bottom PCB face.
6. **Single consolidated checklist:**
   - Group every required dimension into **one short numbered list** (with how to measure each item) so the user measures everything in one pass instead of 5 back-and-forth turns.

## Step 3 — Record Sources in Code

- Store every measured value in `params.py` using valid `forge.dim.Dim` provenance:
  - Caliper / ruler measurement: `Dim(value, "measured YYYY-MM-DD (caliper)")` or `Dim(value, "measured YYYY-MM-DD (ruler)")`
  - Official datasheet or hardware standard: `Dim(value, "datasheet: <url>")` or `Dim(value, "standard: <id>")`
- Note tool accuracy and any planned fit coupon in `SPEC.md`.
