#!/usr/bin/env python3
"""Placeholder flats for the Tower's doll theatre (UX-2, 5 December 2026).

The user chose version B ("dressed"): cut-out props in front of the scenes,
each with a soft drop shadow. Art draws the real flats (PixelLab); until they
land these placeholders hold their file names and sizes, so Art's files are a
drop-in (docs/ux/tower-theatre.md lists them). One art pixel is drawn 2 logical
px big.

    python3 tool/gen_theatre_flats.py        # rewrite assets/visuals/tower_theatre/

Needs Pillow; run from the repository root.
"""
import random
import sys
import os

from PIL import Image, ImageDraw

OUT = 'assets/visuals/tower_theatre'
INK = (11, 13, 20, 255)
SLATE = (57, 74, 80, 255)
CREAM = (231, 225, 205, 255)
SHADE = (201, 194, 166, 255)
MOSS = (46, 111, 104, 255)
MOSSD = (28, 70, 66, 255)
FIRE = (224, 140, 40, 255)
FIRE2 = (240, 200, 80, 255)
IRON = (69, 78, 83, 255)


def rect(d, x0, y0, x1, y1, c):
    if x1 > x0 and y1 > y0:
        d.rectangle([x0, y0, x1 - 1, y1 - 1], fill=c)


def column(w=12, h=64, broken=0):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    top = broken
    rect(d, 1, top, w - 1, h, CREAM)
    rect(d, 1, top, 3, h, SHADE)
    for k in range(4, w - 2, 3):
        rect(d, k, top + 2, k + 1, h - 3, SHADE)
    rect(d, 0, h - 4, w, h, SHADE)
    if broken:
        r = random.Random(7)
        for i in range(1, w - 1, 2):
            rect(d, i, top - r.choice([0, 1, 2]), i + 2, top + 1, CREAM)
    else:
        rect(d, 0, 0, w, 3, SHADE)
    return im


def brazier(w=14, h=26):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rect(d, 2, 12, 12, 14, SLATE)
    rect(d, 6, 14, 8, 22, SLATE)
    rect(d, 3, 22, 11, 24, SLATE)
    d.polygon([(3, 12), (11, 12), (7, 1)], fill=FIRE)
    d.polygon([(5, 12), (9, 12), (7, 6)], fill=FIRE2)
    return im


def plant(w=20, h=14, c=MOSS, c2=MOSSD):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx = w // 2
    for i, dx in enumerate(range(-w // 2 + 2, w // 2 - 1, 3)):
        hh = h - abs(dx) // 2 - 1
        d.polygon([(cx + dx, h - 1), (cx + dx + 2, h - 1), (cx + dx + dx // 3, h - hh)],
                  fill=c if i % 2 == 0 else c2)
    return im


def chain(w=3, h=24):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for y in range(0, h, 3):
        rect(d, 0, y, w, y + 2, IRON if (y // 3) % 2 == 0 else INK)
    return im


def rubble(w=24, h=8):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    r = random.Random(3)
    x = 0
    while x < w:
        bw = r.choice([3, 4, 5])
        bh = r.choice([2, 3, 5, 6])
        rect(d, x, h - bh, min(w, x + bw), h, SHADE if r.random() < .5 else SLATE)
        x += bw
    return im


FLATS = {
    'column.png': column(12, 96),
    'column_broken.png': column(12, 70, broken=14),
    'brazier.png': brazier(),
    'plant_a.png': plant(20, 14),
    'plant_b.png': plant(14, 10, MOSSD, MOSS),
    'chain.png': chain(),
    'rubble.png': rubble(),
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, im in FLATS.items():
        im.save(os.path.join(OUT, name))
        print(name, im.size)


if __name__ == '__main__':
    sys.exit(main())
