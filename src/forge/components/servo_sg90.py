"""TowerPro SG90 micro servo mechanical dimensions (official datasheet).

Note: Clone SG90 servos can vary by 0.2–0.5 mm on body and ear dimensions.
Verify physical parts with calipers for tight press-fit pockets.
"""

from build123d import Align, Box, Part, Pos

from forge.dim import Dim

_DS = "datasheet: http://www.ee.ic.ac.uk/pcheung/teaching/DE1_EE/stores/sg90_datasheet.pdf"

NAME = "TowerPro SG90 Micro Servo"
CATEGORY = "actuator"
VERIFY_WITH_CALIPER = True

BODY_L = Dim(22.5, _DS)
BODY_W = Dim(11.8, _DS)
BODY_H = Dim(22.7, _DS)
EAR_SPAN = Dim(32.2, _DS)
EAR_T = Dim(2.5, _DS)
EAR_Z = Dim(15.9, _DS)
HOLE_PITCH = Dim(27.5, _DS)
HOLE_D = Dim(2.0, _DS)


def body() -> Part:
    """SG90 main housing and mounting ears resting on Z=0, centred in XY."""
    main = Box(BODY_L, BODY_W, BODY_H, align=(Align.CENTER, Align.CENTER, Align.MIN))
    ears = Pos(0, 0, float(EAR_Z)) * Box(
        EAR_SPAN, BODY_W, EAR_T, align=(Align.CENTER, Align.CENTER, Align.MIN)
    )
    return main + ears


def mounting_holes() -> list[tuple[float, float]]:
    """Two mounting ear hole centres (XY relative to servo centre)."""
    hx = float(HOLE_PITCH) / 2.0
    return [(-hx, 0.0), (hx, 0.0)]
