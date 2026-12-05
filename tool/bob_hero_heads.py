#!/usr/bin/env python3
"""Moves the head of every hero idle strip with the breath (UX-2, v2.10.202).

The user's note: the head should move with the body's breath. lock_hero_heads.py
fixed the face (one head on every frame at the frame's own bob); this lifts the
head one more pixel on the frames where the body rises, and fills the neck
gap, so the idle reads as a breath of body and head together. No blink (the
eyes are a few pixels: hand-picked work, not done).

    python3 tool/bob_hero_heads.py             # rewrite the *_idle_east.png strips
    python3 tool/bob_hero_heads.py --dry-run   # only say what it would do

Run it once, on strips locked by lock_hero_heads.py, from the repository root.
Needs Pillow.
"""
import glob
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(__file__)))
import lock_hero_heads as L  # noqa: E402
import png8  # noqa: E402

CELL = 48
FRAMES = 4
FOLDER = 'assets/visuals/heroes/anim'


def bob(strip, extra=None, gap_fill=True):
    frames=[strip.crop((f*CELL,0,(f+1)*CELL,CELL)) for f in range(FRAMES)]
    tops=[L.bbox_rows(fr)[0] for fr in frames]
    lows=[L.bbox_rows(fr)[1] for fr in frames]
    base=max(tops)
    rise=[base-t for t in tops]
    if extra is None:
        extra=[1 if r>0 else 0 for r in rise]
        if not any(extra): extra=[0,0,1,1]
    cut0=L.neck_row(frames[0],tops[0],lows[0])
    out=[]
    for f,fr in enumerate(frames):
        top=tops[f]
        own=L.neck_row(fr,top,lows[f],guess=cut0,reach=2)
        e=extra[f]
        new=fr.copy()
        head=fr.crop((0,top,CELL,top+own))
        new.paste(Image.new('RGBA',(CELL,own),(0,0,0,0)),(0,top))
        new.alpha_composite(head,(0,max(0,top-e)))
        if e and gap_fill:
            below=new.crop((0,top+own,CELL,top+own+1))
            for k in range(e):
                new.alpha_composite(below,(0,top+own-1-k+0))
        out.append(new)
    sheet=Image.new('RGBA',strip.size,(0,0,0,0))
    for f,fr in enumerate(out): sheet.paste(fr,(f*CELL,0))
    return sheet, extra


def main():
    dry = '--dry-run' in sys.argv
    for path in sorted(glob.glob(os.path.join(FOLDER, '*_idle_east.png'))):
        strip = Image.open(path).convert('RGBA')
        out, extra = bob(strip)
        print(os.path.basename(path), extra)
        if not dry:
            out.save(path)
            # Stored as a palette PNG, like every picture that fits 256 colours
            # (qa_png_palette_test).
            pal = png8.palette_version(path)
            if pal is not None:
                rgba, image = pal
                data = png8.encode(path, image, rgba)
                if data is not None:
                    with open(path, 'wb') as f:
                        f.write(data)


if __name__ == '__main__':
    main()
