#!/usr/bin/env python3
"""The two vignettes of the Tower's rules 10 cards (rare rule cards, fuse card).

96 x 64, drawn in the five flat tones of Art's card set (stat_point.png): paper,
tan, navy, black and red; no half-tones. 0 generations: run from the repository
root (needs Pillow); it rewrites assets/visuals/tower_cards/rare_rule.png and
fuse.png.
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


def save(im, name):
    # Pillow's quantize with the exact five tones, no dithering.
    pal = Image.new('P', (1, 1))
    pal.putpalette([c for t in (PAPER, TAN, NAVY, BLACK, RED) for c in t])
    out = im.quantize(palette=pal, dither=Image.Dither.NONE)
    out.save(DIR + name, optimize=True)


if __name__ == '__main__':
    save(rare(), 'rare_rule.png')
    save(fuse(), 'fuse.png')
