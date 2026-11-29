"""Raspberry Pi Zero 2 W mechanical dimensions (official mechanical drawing)."""

from build123d import Align, Box, Part

from forge.dim import Dim

_DS = "datasheet: https://datasheets.raspberrypi.com/rpizero2/raspberry-pi-zero-2-w-mechanical-drawing.pdf"

NAME = "Raspberry Pi Zero 2 W"
CATEGORY = "board"
VERIFY_WITH_CALIPER = False

PCB_L = Dim(65.0, _DS)
PCB_W = Dim(30.0, _DS)
PCB_T = Dim(1.4, _DS)
CORNER_R = Dim(3.0, _DS)
HOLE_D = Dim(2.75, _DS)
HOLE_DX = Dim(58.0, _DS)
HOLE_DY = Dim(23.0, _DS)


def body() -> Part:
    """Simplified PCB envelope on Z=0, centred in XY."""
    return Box(PCB_L, PCB_W, PCB_T, align=(Align.CENTER, Align.CENTER, Align.MIN))


def mounting_holes() -> list[tuple[float, float]]:
    """Four M2.5 mounting hole centres (XY relative to PCB centre)."""
    hx = float(HOLE_DX) / 2.0
    hy = float(HOLE_DY) / 2.0
    return [(-hx, -hy), (hx, -hy), (-hx, hy), (hx, hy)]
