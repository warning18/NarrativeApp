#!/usr/bin/env python3
"""Snowless twins of the Tower's plates with snow painted in (v2.10.53, UX-2).

Offline, from our own files, no generation: the near-white snow pixels are
found as connected blobs; the small isolated specks (falling flakes) anywhere,
and the larger blobs inside a plate's `drifts` rectangles (the drifts lying on
the floor), are filled with the nearest stone colour around them. What lies
outside (a lit window, the moon, light shafts, mist) is left as drawn.

    python3 tool/thaw_plates.py            # writes /tmp/thaw/<name>_thaw.png
    python3 tool/thaw_plates.py --write    # writes assets/visuals/tower_ink/

The output keeps the plate's own palette (PNG8, lossless: no colour is new).
"""
import os
import sys
from collections import deque

from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), '..')
PLATES = os.path.join(ROOT, 'assets', 'visuals', 'tower_ink')

# name -> (drift rectangles (x0, y0, x1, y1) where big blobs are snow, or None
# for the whole plate; keep rectangles where light is drawn and stays)
CONFIG = {
    'fight_band1_scene': ([(0, 545, 360, 640)], [], 170),
    'fight_band2_scene': ([(0, 500, 360, 640)], [], 150),
    'fight_band3_scene': ([], [], 170),
    'fight_band1_dice': (None, [], 165),
    'fight_band3_dice': (None, [], 170),
}

SNOW_MIN = 170   # every channel at least this: snow white
SPECK_AREA = 14  # a blob this small, in a box this small, is a flake
SPECK_BOX = 6


def thaw(src, rects, keep=(), snow_min=SNOW_MIN):
    im = Image.open(src)
    assert im.mode == 'P', f'{src}: expected a palette image'
    w, h = im.size
    pal = im.getpalette()
    px = im.load()

    def white(i):
        r, g, b = pal[i * 3:i * 3 + 3]
        return min(r, g, b) >= snow_min

    snow = [[white(px[x, y]) for x in range(w)] for y in range(h)]
    seen = [[False] * w for _ in range(h)]
    fill = [[False] * w for _ in range(h)]

    def in_rects(x, y):
        return rects is None or any(
            x0 <= x < x1 and y0 <= y < y1 for x0, y0, x1, y1 in rects)

    for y0 in range(h):
        for x0 in range(w):
            if not snow[y0][x0] or seen[y0][x0]:
                continue
            blob = []
            q = deque([(x0, y0)])
            seen[y0][x0] = True
            while q:
                x, y = q.popleft()
                blob.append((x, y))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        nx, ny = x + dx, y + dy
                        if (0 <= nx < w and 0 <= ny < h and snow[ny][nx]
                                and not seen[ny][nx]):
                            seen[ny][nx] = True
                            q.append((nx, ny))
            xs = [p[0] for p in blob]
            ys = [p[1] for p in blob]
            speck = (len(blob) <= SPECK_AREA
                     and max(xs) - min(xs) < SPECK_BOX
                     and max(ys) - min(ys) < SPECK_BOX)
            cx, cy = sum(xs) // len(xs), sum(ys) // len(ys)
            kept = any(x0 <= cx < x1 and y0 <= cy < y1
                       for x0, y0, x1, y1 in keep)
            if speck or (in_rects(cx, cy) and not kept):
                for x, y in blob:
                    fill[y][x] = True
    # Fill from the nearest pixel that stays (a breadth-first sweep).
    out = [[px[x, y] for x in range(w)] for y in range(h)]
    q = deque()
    done = [[not fill[y][x] for x in range(w)] for y in range(h)]
    for y in range(h):
        for x in range(w):
            if done[y][x]:
                q.append((x, y))
    while q:
        x, y = q.popleft()
        # The order turns with the pixel, so a fill does not streak one way.
        order = ((1, 0), (0, 1), (-1, 0), (0, -1))
        k = (x * 7 + y * 13) % 4
        for dx, dy in order[k:] + order[:k]:
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and not done[ny][nx]:
                done[ny][nx] = True
                out[ny][nx] = out[y][x]
                q.append((nx, ny))
    res = Image.new('P', (w, h))
    res.putpalette(pal)
    res.putdata([out[y][x] for y in range(h) for x in range(w)])
    changed = sum(fill[y][x] for y in range(h) for x in range(w))
    return res, changed / (w * h), im.info.get('transparency')


def main():
    write = '--write' in sys.argv
    dest = PLATES if write else '/tmp/thaw'
    os.makedirs(dest, exist_ok=True)
    for name, (rects, keep, snow_min) in CONFIG.items():
        src = os.path.join(PLATES, name + '.png')
        res, share, trans = thaw(src, rects, keep, snow_min)
        path = os.path.join(dest, name + '_thaw.png')
        if trans is not None:
            res.save(path, transparency=trans, optimize=True)
        else:
            res.save(path, optimize=True)
        print(f'{name}: {share * 100:.1f}% of the plate repainted -> {path}')


if __name__ == '__main__':
    main()
