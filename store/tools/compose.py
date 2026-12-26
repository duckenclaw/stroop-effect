#!/usr/bin/env python3
"""Put the logo on the key art and write every Steam image in its exact size.

    python3 store/tools/compose.py <folder with key_art.gd's output>

Sizes and rules: https://partner.steamgames.com/doc/store/assets
Store and library images may show the title but no other words.
"""
import sys
from pathlib import Path

from PIL import Image, ImageFilter

STORE = Path(__file__).resolve().parent.parent
OUT = STORE / "steam"
LOGO = STORE / "logo/stroop-effect-logo.png"
LOGO_SMALL = STORE / "logo/stroop-effect-logo-small.png"

# file -> (art, size, logo, logo width and center as shares of the image)
IMAGES = {
    "store/header_capsule": ("header", (920, 430), LOGO, 0.60, (0.325, 0.42)),
    "store/small_capsule": ("small", (462, 174), LOGO_SMALL, 0.755, (0.5, 0.5)),
    "store/main_capsule": ("main", (1232, 706), LOGO, 0.58, (0.325, 0.31)),
    "store/vertical_capsule": ("vertical", (748, 896), LOGO, 0.88, (0.5, 0.225)),
    "store/page_background": ("page_background", (1438, 810), None, 0, None),
    "library/library_capsule": ("library_capsule", (600, 900), LOGO, 0.92, (0.5, 0.235)),
    "library/library_header": ("header", (920, 430), LOGO, 0.60, (0.325, 0.42)),
    "library/library_hero": ("library_hero", (3840, 1240), None, 0, None),
}


def compose(art, size, logo, share, center):
    image = Image.open(art).convert("RGB")
    assert image.size == size, (art, image.size, size)
    if not logo:
        return image
    title = Image.open(logo).convert("RGBA")
    width = round(size[0] * share)
    title = title.resize((width, round(title.height * width / title.width)), Image.LANCZOS)
    x, y = round(size[0] * center[0] - width / 2), round(size[1] * center[1] - title.height / 2)
    # A soft shadow lifts the logo off the picture.
    shadow = Image.new("L", size, 0)
    shadow.paste(title.getchannel("A"), (x, y + size[1] // 60))
    shadow = shadow.filter(ImageFilter.GaussianBlur(size[1] / 30)).point(lambda v: round(v * 0.6))
    image.paste("#05050c", mask=shadow)
    image.paste(title, (x, y), title)
    return image


def main():
    art = Path(sys.argv[1])
    for name, (view, *rest) in IMAGES.items():
        path = OUT / f"{name}.png"
        path.parent.mkdir(parents=True, exist_ok=True)
        compose(art / f"{view}.png", *rest).save(path, optimize=True)
        print(name, rest[0], f"{path.stat().st_size // 1024} KB")
    (OUT / "library/library_logo.png").write_bytes(LOGO.read_bytes())


main()
