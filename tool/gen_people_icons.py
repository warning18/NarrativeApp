"""The Tower peoples' emblems (2.10.565): the troll, the goblin and the Naga,
48 x 48, in the anvil's style (assets/visuals/races/dwarf.png): flat tones lit
from the top left, a 1 px dark outline and a 1 px cream halo round it.

    python3 tool/gen_people_icons.py

writes assets/visuals/races/tower_{troll,goblin,naga}.png (palette PNGs).
"""
import math
from PIL import Image, ImageDraw

N = 48
OUT = 'assets/visuals/races/tower_%s.png'
INK = (10, 8, 7, 255)
HALO = (220, 215, 205, 255)
GREY = [(239, 231, 212), (192, 187, 177), (168, 161, 148), (120, 115, 106),
        (77, 71, 61)]
GOLD = [(245, 210, 127), (242, 193, 78), (184, 134, 42)]
PALE = [(233, 223, 196), (192, 187, 177), (148, 142, 133)]
NIGHT = [(79, 84, 112), (60, 62, 88), (42, 43, 62)]
WATER = [(115, 190, 211), (79, 143, 186), (60, 94, 139)]
LEAF = [(168, 202, 88), (117, 167, 67), (70, 130, 50)]


def blank():
    return Image.new('RGBA', (N, N), (0, 0, 0, 0))


def shade(mask, ramp, cx, cy, r):
    """Fill [mask] with [ramp], light from the top left: the far side darker."""
    img = blank()
    px = img.load()
    m = mask.load()
    for y in range(N):
        for x in range(N):
            if m[x, y]:
                d = ((x - cx) * 0.7 + (y - cy) * 0.7) / max(r, 1)
                i = 0 if d < -0.45 else 1 if d < 0.25 else 2
                px[x, y] = ramp[min(i, len(ramp) - 1)] + (255,)
    return img


def outline(img):
    """A 1 px dark outline, then a 1 px cream halo, round the figure."""
    def ring(src, colour):
        a = src.split()[3].load()
        out = src.copy()
        o = out.load()
        for y in range(N):
            for x in range(N):
                if a[x, y]:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < N and 0 <= ny < N and a[nx, ny]:
                        o[x, y] = colour
                        break
        return out
    return ring(ring(img, INK), HALO)


def mask_of(draw_fn):
    m = Image.new('1', (N, N), 0)
    draw_fn(ImageDraw.Draw(m))
    return m


def paste(base, top):
    base.alpha_composite(top)
    return base


def troll():
    """A disc half sun and half moon, three tattoo strokes across it."""
    cx, cy, r = 23, 24, 17
    img = blank()
    left = mask_of(lambda d: d.pieslice((cx - r, cy - r, cx + r, cy + r), 90,
                                       270, fill=1))
    right = mask_of(lambda d: d.pieslice((cx - r, cy - r, cx + r, cy + r),
                                        270, 90, fill=1))
    paste(img, shade(left, GOLD, cx, cy, r))
    paste(img, shade(right, NIGHT, cx, cy, r))
    d = ImageDraw.Draw(img)
    # The moon's crescent on the dark half, pale.
    crescent = mask_of(lambda dd: dd.ellipse((cx + 1, cy - 12, cx + 15, cy + 12),
                                             fill=1))
    cut = mask_of(lambda dd: dd.ellipse((cx + 6, cy - 13, cx + 20, cy + 9),
                                        fill=1))
    c, k = crescent.load(), cut.load()
    p = img.load()
    for y in range(N):
        for x in range(N):
            if c[x, y] and not k[x, y] and x > cx:
                p[x, y] = PALE[0 if y < cy else 1] + (255,)
    # The sun's face: a lighter core on the day half.
    for a in (120, 160, 200, 240):
        t = math.radians(a)
        x0 = cx + math.cos(t) * (r - 6)
        y0 = cy - math.sin(t) * (r - 6)
        x1 = cx + math.cos(t) * (r - 2)
        y1 = cy - math.sin(t) * (r - 2)
        d.line((x0, y0, x1, y1), fill=GOLD[0] + (255,), width=1)
    # Three tattoo strokes, short and slanted, across the seam.
    for off in (-8, 0, 8):
        d.line((cx - 4, cy + off + 2, cx + 3, cy + off - 2), fill=INK, width=2)
    # The seam between day and night.
    d.line((cx, cy - r + 1, cx, cy + r - 1), fill=INK, width=1)
    return outline(img)


def goblin():
    """A small cogwheel with a spark flying off one tooth."""
    cx, cy, r = 21, 27, 12
    teeth = 8

    def cog(d):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=1)
        for i in range(teeth):
            t = 2 * math.pi * i / teeth
            x, y = cx + math.cos(t) * (r + 2), cy + math.sin(t) * (r + 2)
            d.rectangle((x - 2.5, y - 2.5, x + 2.5, y + 2.5), fill=1)
    m = mask_of(cog)
    img = shade(m, GREY[1:], cx, cy, r)
    d = ImageDraw.Draw(img)
    d.ellipse((cx - 5, cy - 5, cx + 5, cy + 5), fill=INK)
    d.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), fill=(0, 0, 0, 0))
    # The spark: a four-pointed star off the top right tooth.
    sx, sy = 36, 9
    star = mask_of(lambda dd: dd.polygon(
        [(sx, sy - 7), (sx + 2, sy - 2), (sx + 7, sy), (sx + 2, sy + 2),
         (sx, sy + 7), (sx - 2, sy + 2), (sx - 7, sy), (sx - 2, sy - 2)],
        fill=1))
    paste(img, shade(star, GOLD, sx, sy, 7))
    d.point((31, 15), fill=GOLD[1] + (255,))
    d.point((29, 17), fill=GOLD[2] + (255,))
    return outline(img)


def naga():
    """One open wave with a clear crest, and a leaf apart above it."""
    img = blank()
    # The wave: a band along the foot rising at the right into a crest that
    # curls over to the left and ends in a hook.
    cx, cy, R, r = 27, 27, 15, 8
    def wave(dd):
        dd.pieslice((cx - R, cy - R, cx + R, cy + R), 180, 450, fill=1)
        dd.rectangle((4, cy + r, cx, cy + R), fill=1)
    w = mask_of(wave)
    inner = mask_of(lambda dd: dd.ellipse((cx - r, cy - r, cx + r, cy + r),
                                          fill=1))
    wm, im = w.load(), inner.load()
    for y in range(N):
        for x in range(N):
            if im[x, y]:
                wm[x, y] = 0
    # The hook at the crest's left end, curling down into the hollow.
    hook = mask_of(lambda dd: dd.ellipse((cx - R, cy - 4, cx - R + 9, cy + 5),
                                         fill=1))
    hole = mask_of(lambda dd: dd.ellipse((cx - R + 3, cy - 1, cx - R + 7, cy + 3),
                                         fill=1))
    hm, ho = hook.load(), hole.load()
    for y in range(N):
        for x in range(N):
            if hm[x, y]:
                wm[x, y] = 0 if ho[x, y] else 1
    paste(img, shade(w, [WATER[0], WATER[0], WATER[1]], cx, cy - 8, 16))
    d = ImageDraw.Draw(img)
    # White foam along the crest.
    d.arc((cx - R + 1, cy - R + 1, cx + R - 1, cy + R - 1), 205, 330,
          fill=GREY[0] + (255,), width=2)
    # The leaf, on its own at the top left, a darker green than the water.
    lx, ly = 11, 11
    leaf = mask_of(lambda dd: dd.polygon(
        [(lx - 6, ly + 6), (lx - 4, ly - 1), (lx + 1, ly - 5), (lx + 7, ly - 6),
         (lx + 6, ly), (lx + 2, ly + 5)], fill=1))
    paste(img, outline_only(shade(leaf, LEAF[1:], lx, ly, 7)))
    d = ImageDraw.Draw(img)
    d.line((lx - 5, ly + 5, lx + 5, ly - 5), fill=LEAF[0] + (255,), width=1)
    return outline(img)


def outline_only(img):
    """A 1 px dark outline round a part (no halo)."""
    a = img.split()[3].load()
    out = img.copy()
    o = out.load()
    for y in range(N):
        for x in range(N):
            if a[x, y]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < N and 0 <= ny < N and a[nx, ny]:
                    o[x, y] = INK
                    break
    return out


def save(img, name):
    img.quantize(colors=32, method=Image.Quantize.FASTOCTREE,
                 dither=Image.Dither.NONE).save(OUT % name, optimize=True)


if __name__ == '__main__':
    for name, fn in (('troll', troll), ('goblin', goblin), ('naga', naga)):
        save(fn(), name)
        print('wrote', OUT % name)
