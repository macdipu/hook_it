"""Helpers shared by the Blender-side scripts (import only inside Blender)."""

from __future__ import annotations

import sys


def script_args() -> list[str]:
    """Arguments after ``--`` on the Blender command line."""
    return sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []


def srgb_to_linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def hex_color(hex_str: str, alpha: float = 1.0) -> tuple[float, float, float, float]:
    """``'#RRGGBB'`` (sRGB, as artists pick it) to linear RGBA for Blender."""
    h = hex_str.lstrip("#")
    rgb = [srgb_to_linear(int(h[i : i + 2], 16) / 255.0) for i in (0, 2, 4)]
    return (rgb[0], rgb[1], rgb[2], alpha)


def set_if(obj, attr: str, value) -> None:
    """Set an RNA property only if this Blender version has it."""
    if hasattr(obj, attr):
        setattr(obj, attr, value)
