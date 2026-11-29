"""Alps Alpine EC11 series rotary encoder mechanical dimensions.

Note: Shaft length (15, 20, 25 mm) and bushing height (5, 7 mm) vary by
EC11 sub-variant; SHAFT_H and BUSHING_H reflect the common 20 mm / 7 mm variant.
"""

from build123d import Align, Box, Cylinder, Part, Pos

from forge.dim import Dim

_DS = "datasheet: https://tech.alpsalpine.com/e/products/detail/EC11E15244G1/"

NAME = "Alps EC11 Rotary Encoder"
CATEGORY = "input"
VERIFY_WITH_CALIPER = False

BODY_L = Dim(12.0, _DS)
BODY_W = Dim(12.5, _DS)
BODY_H = Dim(6.0, _DS)
BUSHING_D = Dim(7.0, _DS)
BUSHING_H = Dim(7.0, _DS)
SHAFT_D = Dim(6.0, _DS)
SHAFT_H = Dim(20.0, _DS)


def body() -> Part:
    """EC11 housing, M7 bushing, and shaft on Z=0, centred in XY."""
    housing = Box(BODY_L, BODY_W, BODY_H, align=(Align.CENTER, Align.CENTER, Align.MIN))
    bushing = Cylinder(
        BUSHING_D / 2,
        float(BODY_H) + float(BUSHING_H),
        align=(Align.CENTER, Align.CENTER, Align.MIN),
    )
    shaft = Cylinder(
        SHAFT_D / 2,
        float(BODY_H) + float(SHAFT_H),
        align=(Align.CENTER, Align.CENTER, Align.MIN),
    )
    return housing + bushing + shaft


def keepouts() -> dict[str, Part]:
    """Named clearance volumes relative to the encoder origin."""
    bushing_cut = Pos(0, 0, float(BODY_H)) * Cylinder(
        BUSHING_D / 2,
        BUSHING_H,
        align=(Align.CENTER, Align.CENTER, Align.MIN),
    )
    return {"panel_bushing": bushing_cut}
