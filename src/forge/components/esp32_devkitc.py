"""Espressif ESP32-DevKitC V4 mechanical dimensions (official drawing).

Note: Third-party ESP32-DevKitC clones frequently vary in PCB length, width,
and USB connector placement. Always verify your physical board with calipers.
"""

from build123d import Align, Box, Part

from forge.dim import Dim

_DS = "datasheet: https://docs.espressif.com/projects/esp-idf/en/latest/esp32/hw-reference/esp32/get-started-devkitc.html"

NAME = "ESP32-DevKitC V4"
CATEGORY = "board"
VERIFY_WITH_CALIPER = True

PCB_L = Dim(54.4, _DS)
PCB_W = Dim(27.9, _DS)
PCB_T = Dim(1.6, _DS)
PIN_ROW_PITCH = Dim(25.4, _DS)
PIN_PITCH = Dim(2.54, _DS)


def body() -> Part:
    """Simplified PCB envelope on Z=0, centred in XY."""
    return Box(PCB_L, PCB_W, PCB_T, align=(Align.CENTER, Align.CENTER, Align.MIN))
