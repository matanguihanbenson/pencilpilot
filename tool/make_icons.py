"""Generates PencilPilot's launcher icons and mascot asset from the brand logo.

Run once when the logo changes, then commit the results:

    python tool/make_icons.py path/to/logo.webp

The logo is a full-bleed sunny yellow square with the pencil mascot on it. Every
icon keeps that yellow: legacy icons are the logo itself, and adaptive icons put
the logo on a solid yellow background so the system mask never clips the art and
never shows a seam. The logo's own corner colour is sampled for that background,
so the two layers meet invisibly.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
BACKGROUND = (252, 213, 21)  # sampled from the logo's corners, #FCD515
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"

# Standard launcher densities.
DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}


def square(image: Image.Image, size: int) -> Image.Image:
    return image.resize((size, size), Image.LANCZOS)


def adaptive_foreground(logo: Image.Image, canvas: int, coverage: float) -> Image.Image:
    """The logo centred on a transparent canvas, inside the adaptive safe zone.

    Android draws adaptive icons at 108dp but only guarantees the middle 66dp,
    so the art is kept well inside that: the rest is background yellow.
    """
    art = round(canvas * coverage)
    layer = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    layer.paste(square(logo, art), ((canvas - art) // 2, (canvas - art) // 2))
    return layer


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: python tool/make_icons.py path/to/logo.webp")

    logo = Image.open(sys.argv[1]).convert("RGB")
    if logo.width != logo.height:
        raise SystemExit(f"the logo must be square, got {logo.size}")

    # The mascot shown in the app, at a size that stays crisp on a tablet and
    # small enough that no screen decodes a 1600px asset.
    branding = ROOT / "assets" / "branding"
    branding.mkdir(parents=True, exist_ok=True)
    square(logo, 640).save(branding / "mascot.png", optimize=True)

    for density, scale in DENSITIES.items():
        legacy = round(48 * scale)
        adaptive = round(108 * scale)
        folder = ANDROID_RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        square(logo, legacy).save(folder / "ic_launcher.png", optimize=True)
        adaptive_foreground(logo, adaptive, 0.72).save(
            folder / "ic_launcher_foreground.png", optimize=True
        )

    values = ANDROID_RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        '    <color name="ic_launcher_background">#FCD515</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )

    anydpi = ANDROID_RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )

    web_icons = ROOT / "web" / "icons"
    web_icons.mkdir(parents=True, exist_ok=True)
    square(logo, 192).save(web_icons / "Icon-192.png", optimize=True)
    square(logo, 512).save(web_icons / "Icon-512.png", optimize=True)
    for size in (192, 512):
        maskable = Image.new("RGB", (size, size), BACKGROUND)
        art = round(size * 0.8)
        maskable.paste(square(logo, art), ((size - art) // 2, (size - art) // 2))
        maskable.save(web_icons / f"Icon-maskable-{size}.png", optimize=True)
    square(logo, 48).save(ROOT / "web" / "favicon.png", optimize=True)

    # iOS wants every size the existing asset catalogue lists, derived from its
    # file names so the set stays in step with the catalogue.
    ios_icons = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    if ios_icons.is_dir():
        for icon in ios_icons.glob("Icon-App-*.png"):
            match = re.match(r"Icon-App-(\d+)x(\d+)@(\d+)x\.png", icon.name)
            if not match:
                continue
            points, _, scale = match.groups()
            size = int(points) * int(scale)
            square(logo, size).save(icon, optimize=True)

    print("icons written from", sys.argv[1])


if __name__ == "__main__":
    main()
