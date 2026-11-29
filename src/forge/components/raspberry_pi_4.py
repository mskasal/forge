"""Raspberry Pi 4 Model B mechanical dimensions (official mechanical drawing)."""

from build123d import Align, Box, Part

from forge.dim import Dim

_DS = "datasheet: https://datasheets.raspberrypi.com/rpi4/raspberry-pi-4-mechanical-drawing.pdf"

NAME = "Raspberry Pi 4 Model B"
CATEGORY = "board"
VERIFY_WITH_CALIPER = False

PCB_L = Dim(85.0, _DS)
PCB_W = Dim(56.0, _DS)
PCB_T = Dim(1.4, _DS)
CORNER_R = Dim(3.0, _DS)
HOLE_D = Dim(2.75, _DS)
HOLE_DX = Dim(58.0, _DS)
HOLE_DY = Dim(49.0, _DS)
HOLE_ORIGIN_X = Dim(3.5, _DS)
HOLE_ORIGIN_Y = Dim(3.5, _DS)


def body() -> Part:
    """Simplified PCB envelope on Z=0, centred in XY."""
    return Box(PCB_L, PCB_W, PCB_T, align=(Align.CENTER, Align.CENTER, Align.MIN))


def mounting_holes() -> list[tuple[float, float]]:
    """Four M2.5 mounting hole centres (XY relative to PCB centre).

    The 58.0 × 49.0 mm pattern is offset toward the -X edge (3.5 mm from -X,
    23.5 mm from +X where USB/Ethernet connectors sit).
    """
    x0 = -float(PCB_L) / 2.0 + float(HOLE_ORIGIN_X)
    x1 = x0 + float(HOLE_DX)
    y0 = -float(PCB_W) / 2.0 + float(HOLE_ORIGIN_Y)
    y1 = y0 + float(HOLE_DY)
    return [(x0, y0), (x1, y0), (x0, y1), (x1, y1)]
