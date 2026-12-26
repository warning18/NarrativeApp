"""Stand-in pictures for "the tower lights up", cut from existing plates.

Run from the repository's root: python3 docs/maps/tower-lights/make_standin.py
Writes assets/visuals/tower_lights/: the tower's front with every window
dark, its fires alone (transparent elsewhere), Art's stair with its 24 lamps unlit, and the lamps'
light alone in three pictures. Art's clean plates replace these files; the
window boxes and lamp points live in lib/widgets/tower_lights.dart.
"""
import math
import warnings

import numpy as np
from PIL import Image

warnings.filterwarnings('ignore')
OUT = 'assets/visuals/tower_lights/'
SRC = np.array(Image.open('assets/visuals/tower_plates/plate_c3.png').convert('RGB')).astype(float)
COLX = [(55, 70), (82, 97), (109, 124)]
ROWY = [(17, 34), (42, 61), (67, 86), (92, 110), (118, 136), (143, 161), (168, 187), (194, 213), (220, 240), (247, 268)]
DOOR = (80, 244, 99, 280)
FACADE = (34, 8, 147, 282)


def box(f):
    row = 9 - (f - 1) // 3
    col = (f - 1) % 3
    if f == 2:
        return DOOR
    if col == 1 and row == 2:
        return (81, 60, 98, 87)
    return (COLX[col][0], ROWY[row][0], COLX[col][1], ROWY[row][1])


def warm(a):
    return (a[..., 0] > a[..., 2] + 18) & (a[..., 0] > 70)


def lum(a):
    return a[..., 0] * .5 + a[..., 1] * .4 + a[..., 2] * .1


def dark(a):
    m = warm(a)
    L = lum(a)
    o = a.copy()
    o[m] = np.stack([0.10 * L + 20, 0.14 * L + 26, 0.22 * L + 40], -1)[m]
    return o


def tower():
    lit = SRC.copy()
    patch = lit[118:137, 82:98].copy()  # a lit middle window, for the four empty bays
    for row in (1, 3, 5, 7):
        y0 = ROWY[row][0]
        lit[y0:y0 + 19, 82:98] = patch
    x0, y0, x1, y1 = DOOR  # the door's round window
    yy, xx = np.mgrid[y0:y1, x0:x1]
    r = np.hypot(xx - 89.5, yy - 267)
    d = lit[y0:y1, x0:x1]
    k = (np.clip((9 - r) / 6, 0, 1) * 0.55)[..., None]
    d[:] = np.where((r < 9)[..., None], d * (1 - k) + np.array([200, 90, 40]) * k, d)
    d[r < 3.2] = (235, 150, 60)
    d[r < 1.6] = (255, 220, 140)
    x0, y0, x1, y1 = FACADE
    out = SRC.copy()
    out[y0:y1, x0:x1] = dark(lit[y0:y1, x0:x1])
    dx0, dy0, dx1, dy1 = DOOR
    out[dy0:dy1, dx0:dx1] = SRC[dy0:dy1, dx0:dx1]
    Image.fromarray(out.astype('uint8')).save(OUT + 'tower_dark.png')
    fire = np.zeros((320, 180, 4), 'uint8')
    for f in range(1, 31):
        bx0, by0, bx1, by1 = box(f)
        part = lit[by0:by1, bx0:bx1]
        m = warm(part) if f != 2 else (np.abs(part - SRC[by0:by1, bx0:bx1]).sum(-1) > 12)
        fire[by0:by1, bx0:bx1, :3] = np.where(m[..., None], part, 0)
        fire[by0:by1, bx0:bx1, 3] = m * 255
    Image.fromarray(fire).save(OUT + 'tower_fire.png')
    print('tower boxes:', [box(f) for f in range(1, 31)])


# Art's stair (claude/art, art/handoff/tower-lights/stair_code_*.png): the
# root stair kept, 24 lamps drawn by code (art/pixellab-lights/descent.py).
# The lamp points, sizes and pools below are that script's.
PTS = [(104, 56), (112, 66), (121, 76), (127, 88), (129, 100), (121, 112), (112, 122), (105, 131), (94, 141),
       (84, 151), (75, 162), (67, 171), (55, 180), (48, 191), (51, 202), (59, 212), (70, 222), (81, 230),
       (92, 237), (101, 246), (116, 252), (126, 260), (138, 267), (150, 276)]
BIG = {6, 12, 18, 24}
POOL = (0xDE, 0x9E, 0x41)
LAYERS = 3


def stair():
    """Art's dark plate as it is; the lamps' light apart, in three pictures
    (every third depth in each) so that each lamp's box holds only its own."""
    here = 'docs/maps/tower-lights/art/'
    dark = np.array(Image.open(here + 'stair_code_dark.png').convert('RGB')).astype(int)
    lit = np.array(Image.open(here + 'stair_code_lit.png').convert('RGB')).astype(int)
    Image.fromarray(dark.astype('uint8')).save(OUT + 'stair_dark.png')
    layers = [np.zeros((320, 180, 4), 'uint8') for _ in range(LAYERS)]
    boxes = []
    for i, (x, y) in enumerate(PTS):
        big = (i + 1) in BIG
        w, h = (10, 14) if big else (8, 12)
        rx, ry = (11, 4) if big else (9, 3.4)
        out = layers[i % LAYERS]
        cx, cy = x, y + h + 1
        x0, y0, x1, y1 = x - w // 2, y - 2, x - w // 2 + w, y - 2 + h
        for yy in range(int(cy - ry) - 1, int(cy + ry) + 2):  # the pool, see-through
            for xx in range(int(cx - rx) - 1, int(cx + rx) + 2):
                d = ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2
                if d <= 1 and ((xx + yy) % 2 == 0 or d < 0.35) and not (x0 <= xx < x1 and y0 <= yy < y1):
                    out[yy, xx] = POOL + (int(255 * 0.34 * (1 - d) ** 1.2),)
        part = lit[y0:y1, x0:x1]  # the lamp itself: what differs from the dark one
        m = np.abs(part - dark[y0:y1, x0:x1]).sum(-1) > 0
        out[y0:y1, x0:x1, :3] = np.where(m[..., None], part, out[y0:y1, x0:x1, :3])
        out[y0:y1, x0:x1, 3] = np.where(m, 255, out[y0:y1, x0:x1, 3])
        boxes.append((min(x0, int(cx - rx) - 1), y0, max(x1, int(cx + rx) + 2), int(cy + ry) + 2))
    for k in range(LAYERS):
        own = boxes[k::LAYERS]
        for a in range(len(own)):
            for b in range(a + 1, len(own)):
                A, B = own[a], own[b]
                assert not (max(A[0], B[0]) < min(A[2], B[2]) and max(A[1], B[1]) < min(A[3], B[3])), (A, B)
        Image.fromarray(layers[k]).save(OUT + 'stair_fire_%d.png' % k)
    print('lamp boxes:', boxes)
    print('lamp flames:', [(x - 1, y + 2, x + 1, y + 4) for x, y in PTS])


tower()
stair()
