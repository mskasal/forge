"""Standard T-1 3/4 (5 mm) through-hole LED package dimensions."""

from build123d import Align, Cylinder, Pos, Part, Sphere

from forge.dim import Dim

_STD = "standard: JEDEC-T1-3/4-5mm"

NAME = "5 mm LED (T-1 3/4)"
CATEGORY = "indicator"
VERIFY_WITH_CALIPER = False

BODY_D = Dim(5.0, _STD)
FLANGE_D = Dim(5.8, _STD)
FLANGE_H = Dim(1.0, _STD)
BODY_H = Dim(8.6, _STD)
LEAD_PITCH = Dim(2.54, _STD)


def body() -> Part:
    """T-1 3/4 5 mm LED envelope resting on Z=0 (base of flange), centred in XY."""
    flange = Cylinder(FLANGE_D / 2, FLANGE_H, align=(Align.CENTER, Align.CENTER, Align.MIN))
    dome_z = float(BODY_H) - float(BODY_D) / 2.0
    shaft = Cylinder(BODY_D / 2, dome_z, align=(Align.CENTER, Align.CENTER, Align.MIN))
    dome = Pos(0, 0, dome_z) * Sphere(BODY_D / 2)
    return flange + shaft + dome
