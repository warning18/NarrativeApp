#!/usr/bin/env python3
"""The vignettes of the Tower's rules 10 cards: one for each rare rule card
(Brimming, Spare die, Grudge, Hexborn) and the fuse card, and a general rare
one the rule cards fall back to.

96 x 64, drawn in the five flat tones of Art's card set (stat_point.png): paper,
tan, navy, black and red; no half-tones. 0 generations: run from the repository
root (needs Pillow); it rewrites assets/visuals/tower_cards/rare_rule.png and
fuse.png and rare_<id>.png.
"""
from PIL import Image, ImageDraw

PAPER, TAN, NAVY, BLACK, RED = [
    tuple(c) for c in
    [(232, 224, 203), (200, 190, 160), (40, 40, 64), (10, 10, 20), (168, 48, 48)]
]
DIR = 'assets/visuals/tower_cards/'
W, H = 96, 64


def base():
    im = Image.new('RGB', (W, H), PAPER)
    d = ImageDraw.Draw(im)
    # A tan corner in the lower right, as the set's vignettes have.
    d.polygon([(W, H * 0.45), (W, H), (W * 0.62, H)], fill=TAN)
    return im, d


def diamond(d, cx, cy, rx, ry, **kw):
    d.polygon([(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)], **kw)


def star(d, cx, cy, r, inner, fill):
    pts = []
    for i in range(8):
        a = i * 3.14159265 / 4
        rr = r if i % 2 == 0 else inner
        import math
        pts.append((cx + rr * math.sin(a), cy - rr * math.cos(a)))
    d.polygon(pts, fill=fill)


def rare():
    im, d = base()
    # Nested diamonds (the card backs' own motif), a red eight-point star.
    diamond(d, 48, 32, 40, 28, fill=BLACK)
    diamond(d, 48, 32, 34, 23, fill=PAPER)
    diamond(d, 48, 32, 28, 18, fill=NAVY)
    diamond(d, 48, 32, 22, 14, fill=PAPER)
    star(d, 48, 32, 15, 6, RED)
    d.ellipse([45, 29, 51, 35], fill=BLACK)
    return im


def fuse():
    im, d = base()
    # Two rings overlapping, their lens paper with a red spark: two become one.
    d.ellipse([10, 12, 58, 52], fill=BLACK)
    d.ellipse([38, 12, 86, 52], fill=NAVY)
    d.ellipse([14, 16, 54, 48], fill=PAPER)
    d.ellipse([42, 16, 82, 48], fill=PAPER)
    lens = Image.new('L', (W, H), 0)
    ld = ImageDraw.Draw(lens)
    ld.ellipse([14, 16, 54, 48], fill=255)
    ld2 = Image.new('L', (W, H), 0)
    ImageDraw.Draw(ld2).ellipse([42, 16, 82, 48], fill=255)
    both = Image.new('L', (W, H), 0)
    both.paste(lens, mask=ld2)
    im.paste(Image.new('RGB', (W, H), TAN), mask=both)
    star(d, 48, 32, 9, 3, RED)
    return im


def overflow():
    """Brimming: a flask spilling over its lip, red running down."""
    im, d = base()
    d.rectangle([40, 8, 55, 20], fill=BLACK)          # neck
    d.rectangle([38, 6, 57, 10], fill=BLACK)          # lip
    d.ellipse([22, 18, 74, 62], fill=BLACK)           # body
    d.ellipse([26, 22, 70, 58], fill=PAPER)
    d.ellipse([26, 34, 70, 58], fill=RED)             # the red, near the top
    d.rectangle([26, 34, 70, 46], fill=RED)
    d.rectangle([26, 28, 70, 36], fill=PAPER)
    d.polygon([(26, 36), (38, 33), (50, 37), (62, 33), (70, 36), (70, 40), (26, 40)], fill=RED)
    d.rectangle([42, 10, 53, 20], fill=RED)           # the neck filled
    for x, y in [(58, 6), (63, 12), (60, 19)]:        # drops over the lip
        d.polygon([(x, y), (x + 3, y + 4), (x - 3, y + 4)], fill=RED)
        d.ellipse([x - 3, y + 2, x + 3, y + 8], fill=RED)
    d.rectangle([34, 24, 38, 30], fill=PAPER)         # a glint
    return im


def spare_die():
    """Spare die: a second die, tipped, beside the first."""
    im, d = base()
    def cube(cx, cy, s, top, left, right, pip):
        d.polygon([(cx, cy - s), (cx + s, cy - s // 2), (cx, cy), (cx - s, cy - s // 2)], fill=top)
        d.polygon([(cx - s, cy - s // 2), (cx, cy), (cx, cy + s), (cx - s, cy + s // 2)], fill=left)
        d.polygon([(cx + s, cy - s // 2), (cx, cy), (cx, cy + s), (cx + s, cy + s // 2)], fill=right)
        d.ellipse([cx - 3, cy - s // 2 - 3, cx + 3, cy - s // 2 + 3], fill=pip)
        for ox, oy in [(-s // 2, s // 4 + 2)]:
            d.ellipse([cx + ox - 2, cy + oy - 2, cx + ox + 2, cy + oy + 2], fill=PAPER)
        d.ellipse([cx + s // 2 - 2, cy + s // 4 + 2 - 2, cx + s // 2 + 2, cy + s // 4 + 2 + 2], fill=PAPER)
    cube(34, 36, 20, TAN, NAVY, BLACK, RED)
    cube(68, 30, 14, TAN, BLACK, NAVY, RED)
    return im


def grudge():
    """Grudge: a tally of slights, the fifth struck through in red."""
    im, d = base()
    for i in range(4):
        x = 22 + i * 12
        d.rectangle([x, 10, x + 4, 54], fill=BLACK)
        d.rectangle([x + 1, 12, x + 2, 52], fill=NAVY)
    d.line([(14, 50), (72, 14)], fill=RED, width=4)
    return im


def hexborn():
    """Hexborn: a cracked coin with a red hexagram."""
    im, d = base()
    d.ellipse([20, 4, 76, 60], fill=BLACK)
    d.ellipse([24, 8, 72, 56], fill=TAN)
    d.ellipse([28, 12, 68, 52], fill=PAPER)
    star(d, 48, 32, 17, 6, RED)
    d.line([(60, 10), (52, 24), (58, 32)], fill=BLACK, width=2)   # the crack
    return im


def save(im, name):
    # Pillow's quantize with the exact five tones, no dithering.
    pal = Image.new('P', (1, 1))
    pal.putpalette([c for t in (PAPER, TAN, NAVY, BLACK, RED) for c in t])
    out = im.quantize(palette=pal, dither=Image.Dither.NONE)
    out.save(DIR + name, optimize=True)


if __name__ == '__main__':
    save(rare(), 'rare_rule.png')
    save(fuse(), 'fuse.png')
    save(overflow(), 'rare_overflow.png')
    save(spare_die(), 'rare_spare_die.png')
    save(grudge(), 'rare_grudge.png')
    save(hexborn(), 'rare_hexborn.png')
