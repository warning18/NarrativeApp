#!/usr/bin/env python3
"""The print cards' nine shapes in the five rarity colours.

Reads Art's clean layers (art/handoff/card-gestures-chosen/gesture_<name>_layer_216x400.png
on claude/art; pass their folder) and writes assets/visuals/tower_print/shape_<name>_<rarity>.png:
common ink black, uncommon green, rare Hokusai blue, epic violet, legendary gold. Two-tone
shapes use two shades of the colour; the vellum highlights of the ink circle stay.
Usage: python3 tool/gen_print_shapes.py <folder with the nine layer files>
"""
import sys
from PIL import Image

H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
# dark, main, light, lighter
SHADES = {
    0: ('090a14', '090a14', '394a50', '9aa3a7'),
    1: ('2d5e22', '4f9a3a', '8cc36f', 'c0e0a8'),
    2: ('3c5e8b', '4f8fba', '73bed3', 'a4dddb'),
    3: ('4a2d78', '7a4db0', 'a98ad2', 'd2c0ea'),
    4: ('8e6a1f', 'c9a24b', 'e8cc82', 'f5e4b8'),
}
# source colour -> shade index (0 dark, 1 main, 2 light, 3 lighter)
ROLES = {
    'ink_circle': {'090a14': 1, '10141f': 1},
    'ink_drop': {'090a14': 1},
    'ink_sweep': {'090a14': 1},
    'tonga_planes': {'ad7757': 2, '202e37': 0},
    'tonga_band': {'ad7757': 2, '202e37': 0},
    'wave_arc': {'4f8fba': 1, 'a4dddb': 2},
    'wave_curl': {'4f8fba': 1, 'a4dddb': 2},
    'wave_moon': {'4f8fba': 1, '73bed3': 2, 'a4dddb': 3},
    'wave_spray': {'4f8fba': 1, '3c5e8b': 0},
}

src_dir = sys.argv[1]
for name, roles in ROLES.items():
    src = Image.open(f'{src_dir}/gesture_{name}_layer_216x400.png').convert('RGBA')
    for rarity, shades in SHADES.items():
        im = src.copy()
        px = im.load()
        for y in range(im.height):
            for x in range(im.width):
                p = px[x, y]
                if p[3] == 0:
                    continue
                key = '%02x%02x%02x' % p[:3]
                if key in roles:
                    px[x, y] = H(shades[roles[key]]) + (255,)
        q = im.quantize(colors=64, method=Image.Quantize.FASTOCTREE,
                        dither=Image.Dither.NONE)  # a palette picture
        q.save(f'assets/visuals/tower_print/shape_{name}_{rarity}.png', optimize=True)
