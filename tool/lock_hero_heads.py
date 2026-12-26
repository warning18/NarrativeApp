#!/usr/bin/env python3
"""Locks the head of every hero idle strip to its best frame (UX-2, v2.10.176).

PixelLab drew each frame of the idle strips on its own, so the face is drawn
again in every frame: an eye that comes and goes, a hair streak and the skin
shading that move, a face that seems to change colour. This keeps the breathing
(the body) and fixes the face: the head (the top part of the figure, its
face, hair and eyes) of the frame whose face is drawn most fully (most
colours: the eye, the mouth) is copied onto every frame, at that frame's
own vertical bob, over what PixelLab drew there.

    python3 tool/lock_hero_heads.py            # rewrite assets/visuals/heroes/anim/*_idle_east.png
    python3 tool/lock_hero_heads.py --dry-run  # only say what it would do
    python3 tool/lock_hero_heads.py --gif DIR  # also write before/after GIFs to DIR

The head is the top HEAD_SHARE of the figure's height (the chibi figures are
about 2.5 heads tall); the cut is made where the figure is narrowest around
that height (the neck), so the seam falls on the neck. Run it from the
repository root. Needs Pillow. It is not idempotent-safe against new art: run
it again on freshly generated strips only.
"""
import glob
import os
import sys

from PIL import Image

FOLDER = 'assets/visuals/heroes/anim'
CELL = 48
FRAMES = 4
HEAD_SHARE = 0.40


def bbox_rows(img):
    """First and last rows holding a pixel."""
    a = img.getchannel('A')
    box = a.getbbox()
    return (box[1], box[3] - 1) if box else (0, 0)


def row_width(img, y):
    a = img.getchannel('A')
    xs = [x for x in range(img.width) if a.getpixel((x, y)) > 0]
    return (xs[-1] - xs[0] + 1) if xs else 0


def neck_row(frame, top, bottom, guess=None, reach=3):
    """The row (relative to top) where the head ends: the narrowest row near
    [guess] (default HEAD_SHARE of the figure's height), searched in a window
    of +-[reach] rows."""
    height = bottom - top + 1
    if guess is None:
        guess = round(height * HEAD_SHARE)
    best, best_w = guess, 10 ** 6
    for k in range(guess - reach, guess + reach + 1):
        w = row_width(frame, top + k)
        if w < best_w:
            best, best_w = k, w
    return best


def detail(frame, top, cut):
    """How many different colours the head of [frame] holds: the frame whose
    face is drawn most fully (an eye, a mouth) has the most."""
    head = frame.crop((0, top, CELL, top + cut))
    data = head.get_flattened_data() if hasattr(head, 'get_flattened_data') else head.getdata()
    return len({p for p in data if p[3] > 0})


def lock(strip):
    frames = [strip.crop((f * CELL, 0, (f + 1) * CELL, CELL)) for f in range(FRAMES)]
    tops = [bbox_rows(fr)[0] for fr in frames]
    top0, bottom0 = bbox_rows(frames[0])
    cut = neck_row(frames[0], top0, bottom0)
    # The head to keep: the frame whose face is the most fully drawn.
    ref = max(range(FRAMES), key=lambda f: (detail(frames[f], tops[f], cut), -f))
    cut = neck_row(frames[ref], tops[ref], bbox_rows(frames[ref])[1])
    head = frames[ref].crop((0, tops[ref], CELL, tops[ref] + cut))
    ref_cut = cut
    out = []
    for f, fr in enumerate(frames):
        top = tops[f]
        # This frame's own neck: the head is set so that its bottom row sits
        # right on it (PixelLab drew the head a row taller or shorter in some
        # frames: a fixed top would leave a gap, or a head sunk in the body).
        own = neck_row(fr, top, bbox_rows(fr)[1], guess=ref_cut, reach=2)
        new = fr.copy()
        new.paste(Image.new('RGBA', (CELL, own), (0, 0, 0, 0)), (0, top))
        new.alpha_composite(head, (0, top + own - ref_cut))
        out.append(new)
    sheet = Image.new('RGBA', strip.size, (0, 0, 0, 0))
    for f, fr in enumerate(out):
        sheet.paste(fr, (f * CELL, 0))
    return sheet, (cut, ref)


def main(argv):
    dry = '--dry-run' in argv
    gifs = argv[argv.index('--gif') + 1] if '--gif' in argv else None
    for path in sorted(glob.glob(os.path.join(FOLDER, '*_idle_east.png'))):
        strip = Image.open(path).convert('RGBA')
        locked, (cut, ref) = lock(strip)
        name = os.path.basename(path)
        print(f'{name}: head {cut} rows, kept from frame {ref}')
        if gifs:
            os.makedirs(gifs, exist_ok=True)
            for tag, im in (('before', strip), ('after', locked)):
                pics = [im.crop((f * CELL, 0, (f + 1) * CELL, CELL)).resize((CELL * 4, CELL * 4), Image.NEAREST) for f in range(FRAMES)]
                bg = []
                for p in pics:
                    b = Image.new('RGBA', p.size, (40, 44, 60, 255))
                    b.alpha_composite(p)
                    bg.append(b.convert('P', palette=Image.ADAPTIVE))
                bg[0].save(os.path.join(gifs, name.replace('.png', f'_{tag}.gif')), save_all=True, append_images=bg[1:], duration=180, loop=0)
        if not dry:
            locked.save(path)


if __name__ == '__main__':
    main(sys.argv[1:])
