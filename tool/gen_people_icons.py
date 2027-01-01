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
    """A wave seen from the side: a low swell rising to one breaking crest,
    three points of foam at its lip."""
    img = blank()
    # The swell from the left, rising to the crest at the right; its front
    # falls steep and hollow, the lip leaning forward over it.
    body = [(2, 40), (2, 35), (7, 33), (11, 34), (15, 31), (20, 27),
            (25, 21), (30, 15), (35, 12), (40, 12), (44, 15), (46, 19),
            (43, 18), (40, 18), (37, 21), (36, 26), (38, 31), (42, 35),
            (45, 40)]
    w = mask_of(lambda d: d.polygon(body, fill=1))
    paste(img, shade(w, WATER, 30, 16, 20))
    d = ImageDraw.Draw(img)
    # The lighter back of the swell, the dark hollow under the lip.
    d.line([(4, 35), (8, 34), (12, 34), (16, 31), (21, 26), (26, 20),
            (31, 15)], fill=WATER[0] + (255,), width=2)
    d.polygon([(40, 19), (38, 22), (38, 27), (40, 31), (42, 27), (42, 21)],
              fill=WATER[2] + (255,))
    # Foam along the crest and three points thrown off the lip.
    d.line([(32, 14), (36, 12), (40, 12), (44, 15), (46, 19)],
           fill=GREY[0] + (255,), width=2)
    for x, y in ((46, 23), (44, 25), (46, 27)):
        d.point((x, y), fill=GREY[0] + (255,))
    # Foam along the foot.
    d.line([(4, 38), (14, 37), (24, 38), (34, 37), (42, 38)],
           fill=GREY[1] + (255,), width=1)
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
