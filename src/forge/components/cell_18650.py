"""IEC 61960 cylindrical 18650 Li-ion cell (unprotected max envelope).

Note: This envelope is for unprotected flat-top 18650 cells (max Ø18.3 × 65.0 mm).
Protected 18650 cells (with protection PCB / button top) are typically 68–70 mm
long and MUST be measured with calipers before designing a battery holder.
"""

from build123d import Align, Cylinder, Part

from forge.dim import Dim

_STD = "standard: IEC-61960-18650"

NAME = "18650 Li-ion Cell (unprotected)"
CATEGORY = "power"
VERIFY_WITH_CALIPER = False

CELL_D = Dim(18.3, _STD)
CELL_L = Dim(65.0, _STD)


def body() -> Part:
    """Cylindrical 18650 cell standing upright on Z=0, centred in XY."""
    return Cylinder(CELL_D / 2, CELL_L, align=(Align.CENTER, Align.CENTER, Align.MIN))
