"""Standard 6×6 mm through-hole tactile pushbutton (Omron B3F-1000 standard).

Note: Total height varies by plunger variant (4.3, 5.0, 7.0, 9.5 mm); TOTAL_H
reflects the standard 4.3 mm height variant.
"""

from build123d import Align, Box, Cylinder, Part

from forge.dim import Dim

_DS = "datasheet: https://omronfs.omron.com/en_US/ecb/products/pdf/en-b3f.pdf"

NAME = "6×6 mm Tactile Switch"
CATEGORY = "input"
VERIFY_WITH_CALIPER = False

BODY_L = Dim(6.0, _DS)
BODY_W = Dim(6.0, _DS)
BODY_H = Dim(3.5, _DS)
TOTAL_H = Dim(4.3, _DS)
PLUNGER_D = Dim(3.5, _DS)
PIN_PITCH_X = Dim(6.5, _DS)
PIN_PITCH_Y = Dim(4.5, _DS)


def body() -> Part:
    """6×6 mm tactile switch body + plunger on Z=0, centred in XY."""
    base = Box(BODY_L, BODY_W, BODY_H, align=(Align.CENTER, Align.CENTER, Align.MIN))
    plunger = Cylinder(PLUNGER_D / 2, TOTAL_H, align=(Align.CENTER, Align.CENTER, Align.MIN))
    return base + plunger
