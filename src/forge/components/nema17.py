"""NEMA 17 stepper motor faceplate and envelope (NEMA ICS 16 Size 17 standard).

Note: Motor body length varies by torque rating (typically 20–60 mm); BODY_L
reflects a common 40.0 mm body. Verify your motor's body length with calipers.
"""

from build123d import Align, Box, Cylinder, Part, Pos

from forge.dim import Dim

_STD = "standard: NEMA-ICS-16-Size17"

NAME = "NEMA 17 Stepper Motor"
CATEGORY = "actuator"
VERIFY_WITH_CALIPER = False

FACE_W = Dim(42.3, _STD)
BODY_L = Dim(40.0, _STD)
BOLT_PITCH = Dim(31.0, _STD)
BOLT_THREAD = Dim(3.0, _STD)
PILOT_D = Dim(22.0, _STD)
PILOT_H = Dim(2.0, _STD)
SHAFT_D = Dim(5.0, _STD)
SHAFT_L = Dim(24.0, _STD)


def body() -> Part:
    """NEMA 17 motor body, pilot boss, and shaft resting on Z=0, centred in XY."""
    motor = Box(FACE_W, FACE_W, BODY_L, align=(Align.CENTER, Align.CENTER, Align.MIN))
    pilot = Cylinder(
        PILOT_D / 2,
        float(BODY_L) + float(PILOT_H),
        align=(Align.CENTER, Align.CENTER, Align.MIN),
    )
    shaft = Cylinder(
        SHAFT_D / 2,
        float(BODY_L) + float(SHAFT_L),
        align=(Align.CENTER, Align.CENTER, Align.MIN),
    )
    return motor + pilot + shaft


def mounting_holes() -> list[tuple[float, float]]:
    """Four M3 faceplate mounting hole centres (XY relative to motor centre)."""
    h = float(BOLT_PITCH) / 2.0
    return [(-h, -h), (h, -h), (-h, h), (h, h)]


def keepouts() -> dict[str, Part]:
    """Pilot boss and shaft clearance volumes above the faceplate."""
    pilot_cut = Pos(0, 0, float(BODY_L)) * Cylinder(
        PILOT_D / 2,
        PILOT_H,
        align=(Align.CENTER, Align.CENTER, Align.MIN),
    )
    return {"pilot_boss": pilot_cut}
