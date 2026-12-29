"""The pictures of "the tower lights up", cut from Art's plates.

Run from the repository's root: python3 docs/maps/tower-lights/make_standin.py
Reads Art's pairs kept in docs/maps/tower-lights/art/ (as delivered on
claude/art, art/handoff/tower-lights/: tower_C_*, stair_code_*, tables.json)
and writes assets/visuals/tower_lights/: each plate dark, and its lights
alone (transparent elsewhere). Prints the window and lamp boxes that
lib/widgets/tower_lights.dart keeps in its two tables.
"""
import json
import warnings

import numpy as np
from PIL import Image

warnings.filterwarnings('ignore')
OUT = 'assets/visuals/tower_lights/'
ART = 'docs/maps/tower-lights/art/'


def save(a, path):
    """A PNG with a palette (the repository stores no RGBA picture that fits
    256 colours); see-through colours keep their own alpha."""
    a = np.asarray(a).astype('uint8')
    if a.shape[-1] == 3:
        a = np.concatenate([a, np.full(a.shape[:2] + (1,), 255, 'uint8')], -1)
    colours, index = np.unique(a.reshape(-1, 4), axis=0, return_inverse=True)
    assert len(colours) <= 256, (path, len(colours))
    im = Image.fromarray(index.reshape(a.shape[:2]).astype('uint8'), 'P')
    im.putpalette(colours[:, :3].reshape(-1).tolist())
    if (colours[:, 3] < 255).any():
        im.info['transparency'] = bytes(colours[:, 3].tolist())
    im.save(path, optimize=True)


def tower():
    """Art's plate C: its dark front as it is, and the 30 windows' fires."""
    dark = np.array(Image.open(ART + 'tower_C_dark.png').convert('RGB')).astype(int)
    lit = np.array(Image.open(ART + 'tower_C_lit.png').convert('RGB')).astype(int)
    d = np.abs(lit - dark).sum(-1) > 0
    # The side buildings' windows and candles must not read as floors won:
    # every warm pixel outside the thirty windows is dimmed to cold stone,
    # but the two lanterns at the top corners.
    warm = (dark[..., 0] > dark[..., 2] + 30) & (dark[..., 0] > 90)
    keep = np.zeros_like(warm)
    keep[0:27, 13:31] = True
    keep[0:27, 149:167] = True
    side = warm & ~keep
    lum = dark[..., 0] * .5 + dark[..., 1] * .4 + dark[..., 2] * .1
    cold = np.stack([0.16 * lum + 22, 0.20 * lum + 30, 0.26 * lum + 44], -1)
    dark = np.where(side[..., None], cold, dark).astype(int)
    save(dark, OUT + 'tower_dark.png')
    fire = np.zeros((320, 180, 4), 'uint8')
    fire[..., :3] = np.where(d[..., None], lit, 0)
    fire[..., 3] = d * 255
    save(fire, OUT + 'tower_fire.png')
    boxes = []
    for w in json.load(open(ART + 'tables.json'))['windows']:
        u = w['uniform_box']
        boxes.append((min(u['x'], w['x']), min(u['y'], w['y']),
                      max(u['x'] + u['w'], w['x'] + w['w']), max(u['y'] + u['h'], w['y'] + w['h'])))
    # The lowest row's glow on the ledge, a few rows under its frame, is
    # the window's own.
    for i, (x0, y0, x1, y1) in enumerate(boxes[:3]):
        below = np.nonzero(d[y1:y1 + 5, x0:x1].any(axis=1))[0]
        if len(below):
            boxes[i] = (x0, y0, x1, y1 + int(below.max()) + 1)
    covered = np.zeros_like(d)
    for i, (x0, y0, x1, y1) in enumerate(boxes):
        assert not covered[y0:y1, x0:x1].any(), ('windows overlap', i + 1)
        covered[y0:y1, x0:x1] = True
    assert not (d & ~covered).any(), 'a lit pixel lies outside every window'
    print('tower boxes:', boxes)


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
    dark = np.array(Image.open(ART + 'stair_code_dark.png').convert('RGB')).astype(int)
    lit = np.array(Image.open(ART + 'stair_code_lit.png').convert('RGB')).astype(int)
    save(dark, OUT + 'stair_dark.png')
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
        save(layers[k], OUT + 'stair_fire_%d.png' % k)
    print('lamp boxes:', boxes)
    print('lamp flames:', [(x - 1, y + 2, x + 1, y + 4) for x, y in PTS])


tower()
stair()
