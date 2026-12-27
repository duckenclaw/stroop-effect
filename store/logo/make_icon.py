#!/usr/bin/env python3
"""Draw the game's icon: the logo's S, with its waves running on to the edges.

    pip install shapely pillow numpy
    python3 make_icon.py

Writes icon.png in the project's root. The whole title can't be read at 32 pixels, one letter can.
"""
import math

from PIL import Image, ImageDraw
from shapely.affinity import translate

from letters import layout, warp
from make_logo import BLUE, CREAM, GREEN, HERE, INK, RED, mask

SIZE = 1024
CORNER = 0.19  # radius, as a share of the size
LETTER = 0.60  # height of the letter, as a share of the size
WAVE = 8.5     # width of a wave, in hundredths of a letter's height
LINE = 3.0     # ink between two waves


def main():
    wave = lambda x, y: (x + 9 * math.sin(y / 34), y + 15 * math.sin(x / 88 + 0.6))
    letter = warp(layout()[0][-1], wave).buffer(0)
    x0, y0, x1, y1 = letter.bounds
    letter = translate(letter, -(x0 + x1) / 2, -(y0 + y1) / 2)
    half = (y1 - y0) / LETTER / 2
    view = (-half, -half, half, half)

    rings = []
    distance = LINE * 1.6
    colors = [GREEN, BLUE, RED]
    while distance < half * 1.5:
        rings += [(distance, INK), (distance + WAVE, colors[len(rings) // 2 % 3])]
        distance += WAVE + LINE
    image = Image.new("RGB", (SIZE, SIZE), INK)
    for reach, color in reversed(rings):
        image.paste(color, mask=mask(letter.buffer(reach), view, SIZE))
    image.paste(CREAM, mask=mask(letter, view, SIZE))

    corners = Image.new("L", (SIZE * 2, SIZE * 2), 0)
    ImageDraw.Draw(corners).rounded_rectangle((0, 0, SIZE * 2 - 1, SIZE * 2 - 1), SIZE * 2 * CORNER, fill=255)
    image.putalpha(corners.resize((SIZE, SIZE), Image.LANCZOS))
    image.save(HERE.parent.parent / "icon.png", optimize=True)


main()
