#!/usr/bin/env python3
"""Draw the logo: warped block letters inside waves of the game's three colors.

    pip install shapely pillow numpy
    python3 make_logo.py

Writes the vector and transparent PNGs here, and the distance field the menu animates
(assets/resources/textures/logo_distance.png, drawn by assets/resources/shaders/logo.gdshader).
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from shapely.ops import unary_union

from letters import layout, warp

HERE = Path(__file__).resolve().parent
TEXTURE = HERE.parent.parent / "assets/resources/textures/logo_distance.png"
BLUE, GREEN, RED = "#2f9bff", "#4dff88", "#ff3f57"
INK, CREAM = "#0a0a12", "#fff4dc"
SUPERSAMPLE = 3

# Distances from the letters, in units of a hundredth of a letter's height. The shader has the same.
GAP = 6.0     # ink around the letters
EDGE = 42.0   # where the logo ends
INSIDE = 10.0  # how deep into the letters the distance field goes


def letters():
    wave = lambda x, y: (x + 9 * math.sin(y / 34), y + 15 * math.sin(x / 88 + 0.6))
    return unary_union([warp(shape, wave) for *_, shape in layout()]).buffer(0)


def frame(margin):
    x0, y0, x1, y1 = letters().bounds
    return x0 - margin, y0 - margin, x1 + margin, y1 + margin


def polygons(shape):
    return [] if shape.is_empty else [shape] if shape.geom_type == "Polygon" else list(shape.geoms)


def mask(shape, view, width):
    """The shape as an antialiased grayscale image."""
    x0, y0, x1, y1 = view
    scale = width * SUPERSAMPLE / (x1 - x0)
    size = (width * SUPERSAMPLE, round((y1 - y0) * scale))
    image = Image.new("L", size, 0)
    points = lambda ring: [((x - x0) * scale, (y - y0) * scale) for x, y in ring.coords]
    for polygon in polygons(shape):
        part = Image.new("L", size, 0)
        draw = ImageDraw.Draw(part)
        draw.polygon(points(polygon.exterior), fill=255)
        for hole in polygon.interiors:
            draw.polygon(points(hole), fill=0)
        image.paste(255, mask=part)
    return image.resize((width, round(size[1] / SUPERSAMPLE)), Image.LANCZOS)


def layers(rings):
    """[(shape, color)] from the outside in. `rings` is [(outer distance, color)]."""
    base = letters()
    return [(base.buffer(distance), color) for distance, color in rings] + [(base, CREAM)]


def save(name, rings, width):
    view = frame(rings[0][0] + 1)
    image = None
    paths = []
    for shape, color in layers(rings):
        stencil = mask(shape, view, width)
        image = image or Image.new("RGBA", stencil.size, INK + "00")
        image.alpha_composite(Image.merge("RGBA", [*Image.new("RGB", stencil.size, color).split(), stencil]))
        d = "".join("M" + "L".join(f"{x:.1f},{y:.1f}" for x, y in ring.coords[:-1]) + "Z"
                    for p in polygons(shape.simplify(0.05)) for ring in (p.exterior, *p.interiors))
        paths.append(f'<path fill="{color}" fill-rule="evenodd" d="{d}"/>')
    image.save(HERE / f"{name}.png", optimize=True)
    x0, y0, x1, y1 = view
    (HERE / f"{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{x0:.1f} {y0:.1f} {x1 - x0:.1f} {y1 - y0:.1f}">\n'
        + "\n".join(paths) + "\n</svg>\n")
    print(name, image.size)


def save_distance_field(width):
    """Gray says how far a pixel is from the letters: 0 deep inside them, 1 at the logo's edge or beyond."""
    base, view = letters(), frame(EDGE + 4)
    steps = np.arange(-INSIDE + 0.5, EDGE + 4, 1.0)
    inside = sum(np.asarray(mask(base.buffer(step), view, width), np.float32) / 255 for step in steps)
    field = 1 - inside / len(steps)
    TEXTURE.parent.mkdir(exist_ok=True)
    Image.fromarray((field * 255).round().astype("uint8")).save(TEXTURE, optimize=True)
    print("distance field", field.shape[::-1], "covers", -INSIDE, "to", EDGE + 4)


if __name__ == "__main__":
    save("stroop-effect-logo", [(EDGE, INK), (36, RED), (30, INK), (24, BLUE), (18, INK), (12, GREEN), (GAP, INK)], 1280)
    # Fewer and wider waves, so they survive Steam's smallest capsule.
    save("stroop-effect-logo-small", [(31, INK), (26, RED), (19.5, BLUE), (13, GREEN), (6.5, INK)], 1280)
    save_distance_field(1024)
