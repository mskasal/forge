"""Standard panel cutout and plug boot keepout dimensions for common connectors."""

from __future__ import annotations

from dataclasses import dataclass

from forge.dim import Dim

_USB_C_STD = "standard: IEC-62680-1-3"
_MICRO_USB_STD = "standard: USB-IF-Micro-B-1.01"
_AUDIO_35_STD = "standard: IEC-60603-11"
_DC_BARREL_STD = "standard: IEC-60130-10"
_JST_PH_DS = "datasheet: https://www.jst-mfg.com/product/pdf/eng/ePH.pdf"
_JST_XH_DS = "datasheet: https://www.jst-mfg.com/product/pdf/eng/eXH.pdf"


@dataclass(frozen=True)
class Connector:
    """Connector panel cutout and mating plug boot keepout dimensions (mm)."""

    code: str
    cutout_w: Dim
    cutout_h: Dim
    cutout_r: Dim
    boot_w: Dim | None = None
    boot_h: Dim | None = None
    boot_depth: Dim | None = None


USB_C = Connector(
    code="USB_C",
    cutout_w=Dim(9.0, _USB_C_STD),
    cutout_h=Dim(3.2, _USB_C_STD),
    cutout_r=Dim(1.6, _USB_C_STD),
    boot_w=Dim(13.0, _USB_C_STD),
    boot_h=Dim(7.0, _USB_C_STD),
    boot_depth=Dim(10.0, _USB_C_STD),
)

MICRO_USB = Connector(
    code="MICRO_USB",
    cutout_w=Dim(8.0, _MICRO_USB_STD),
    cutout_h=Dim(3.0, _MICRO_USB_STD),
    cutout_r=Dim(0.8, _MICRO_USB_STD),
    boot_w=Dim(11.5, _MICRO_USB_STD),
    boot_h=Dim(6.5, _MICRO_USB_STD),
    boot_depth=Dim(10.0, _MICRO_USB_STD),
)

AUDIO_35MM = Connector(
    code="AUDIO_35MM",
    cutout_w=Dim(6.5, _AUDIO_35_STD),
    cutout_h=Dim(6.5, _AUDIO_35_STD),
    cutout_r=Dim(3.25, _AUDIO_35_STD),
    boot_w=Dim(10.0, _AUDIO_35_STD),
    boot_h=Dim(10.0, _AUDIO_35_STD),
    boot_depth=Dim(12.0, _AUDIO_35_STD),
)

DC_BARREL_55x21 = Connector(
    code="DC_BARREL_55x21",
    cutout_w=Dim(8.2, _DC_BARREL_STD),
    cutout_h=Dim(8.2, _DC_BARREL_STD),
    cutout_r=Dim(4.1, _DC_BARREL_STD),
    boot_w=Dim(11.5, _DC_BARREL_STD),
    boot_h=Dim(11.5, _DC_BARREL_STD),
    boot_depth=Dim(14.0, _DC_BARREL_STD),
)

JST_PH_2 = Connector(
    code="JST_PH_2",
    cutout_w=Dim(6.4, _JST_PH_DS),
    cutout_h=Dim(5.0, _JST_PH_DS),
    cutout_r=Dim(0.5, _JST_PH_DS),
    boot_w=Dim(7.0, _JST_PH_DS),
    boot_h=Dim(5.5, _JST_PH_DS),
    boot_depth=Dim(8.0, _JST_PH_DS),
)

JST_XH_2 = Connector(
    code="JST_XH_2",
    cutout_w=Dim(8.0, _JST_XH_DS),
    cutout_h=Dim(6.3, _JST_XH_DS),
    cutout_r=Dim(0.5, _JST_XH_DS),
    boot_w=Dim(8.6, _JST_XH_DS),
    boot_h=Dim(6.8, _JST_XH_DS),
    boot_depth=Dim(10.0, _JST_XH_DS),
)

CONNECTORS: dict[str, Connector] = {
    "USB_C": USB_C,
    "MICRO_USB": MICRO_USB,
    "AUDIO_35MM": AUDIO_35MM,
    "DC_BARREL_55x21": DC_BARREL_55x21,
    "JST_PH_2": JST_PH_2,
    "JST_XH_2": JST_XH_2,
}
