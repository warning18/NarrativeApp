#!/usr/bin/env python3
"""The goblin weapons' placeholder pictures (UX, 2.10.567): one 96 x 96 picture per
weapon and part count (1 to 7), 1 art px = 1 dp, the mass centred on column 48
and resting on row 92 (three empty rows under it). Art's own pictures take the
same names (`<weapon>_<n>.png`), so nothing else changes.

    python3 tool/gen_goblin_weapon_placeholders.py      (needs Pillow)

The seven `boom_hammer_<n>.png` are Art's (art/handoff/goblin-weapons/boom_hammer_slab/parts7_stone); the other weapons are drawn here until Art's arrive.
"""
import os, shutil, sys
from PIL import Image, ImageDraw
S1=(124,132,140,255); S2=(92,100,110,255); S3=(62,68,78,255); IR=(40,44,52,255); IR2=(66,72,82,255); EDGE=(20,20,28,255)
EMB=(255,118,42,255); EMB2=(255,190,90,255); GRN=(110,214,120,255); INK=(90,150,230,255)
TIERS=[10,14,18,22,26,28,30]
def brut(n, weapon='hammer'):
    """32x32 art px brutalist machine: a stone-and-iron block, grey, one slit of light; each part adds a tier, so the silhouette grows"""
    im=Image.new('RGBA',(32,32),(0,0,0,0)); d=ImageDraw.Draw(im)
    if n<=0: return im
    n=min(n,7); y=31; slit={'hammer':EMB,'crossbow':EMB,'stink':GRN,'heal':GRN,'ink':INK}[weapon]
    tops=[]
    for i in range(n):
        w=TIERS[n-1-i]; h=4 if n<=5 else 3; x0=16-w//2; y1=y; y0=y-h+1
        d.rectangle([x0-1,y0-1,x0+w,y1+1],fill=EDGE); d.rectangle([x0,y0,x0+w-1,y1],fill=S2)
        d.rectangle([x0,y0,x0+w-1,y0],fill=S1); d.rectangle([x0,y1,x0+w-1,y1],fill=S3); d.rectangle([x0+w-3,y0,x0+w-1,y1],fill=S3) if w>8 else None
        d.point((x0+2,y0+2),fill=S3) if i%2==0 else d.point((x0+w-5,y0+2),fill=S1)   # raw pitting, no shiny rivets
        tops.append((x0,y0,w,h)); y=y0-1
    # iron bands
    for i in (2,5):
        if i<n:
            x0,y0,w,h=tops[i]; d.rectangle([x0,y0+1,x0+w-1,y0+2],fill=IR); d.point((x0+1,y0+1),fill=IR2)
    # the one slit of light
    if n>=2:
        x0,y0,w,h=tops[1]; L=min(2+n,9); d.rectangle([16-L//2,y0+2,16-L//2+L-1,y0+2],fill=slit)
        if n>=5: d.rectangle([16-L//2+1,y0+3,16-L//2+L-2,y0+3],fill=(slit[0]//2,slit[1]//2,slit[2]//2,255))
    x0,y0,w,h=tops[-1]
    if weapon=='hammer':
        # the head: a raw slab wider than the body, with iron caps
        hw=min(w+6,32); hx=16-hw//2
        d.rectangle([hx-1,y0-6,hx+hw,y0],fill=EDGE); d.rectangle([hx,y0-5,hx+hw-1,y0-1],fill=S1); d.rectangle([hx,y0-2,hx+hw-1,y0-1],fill=S3)
        d.rectangle([hx,y0-5,hx+2,y0-1],fill=IR); d.rectangle([hx+hw-3,y0-5,hx+hw-1,y0-1],fill=IR)
    elif weapon=='crossbow':
        d.rectangle([2,y0-3,29,y0-2],fill=IR); d.rectangle([1,y0-4,3,y0-2],fill=IR); d.rectangle([28,y0-4,30,y0-2],fill=IR)
        d.rectangle([16,y0-9,16,y0-3],fill=IR2); d.point((16,y0-10),fill=S1)
    elif weapon=='stink':
        d.rectangle([14,y0-4,18,y0-1],fill=EDGE); d.rectangle([15,y0-3,17,y0-1],fill=IR); d.point((16,y0-5),fill=EMB)
    elif weapon=='heal':
        d.rectangle([15,y0-5,17,y0-1],fill=EDGE); d.rectangle([16,y0-4,16,y0-2],fill=GRN); d.rectangle([15,y0-3,17,y0-3],fill=GRN)
    elif weapon=='ink':
        d.rectangle([20,y0-8,22,y0-1],fill=EDGE); d.rectangle([21,y0-7,21,y0-2],fill=IR); d.rectangle([21,y0-8,27,y0-7],fill=IR); d.point((27,y0-6),fill=INK)
    return im

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'visuals', 'goblin_weapons')
WEAPONS = {'boom_hammer': 'hammer', 'auto_crossbow': 'crossbow', 'stink_bomb': 'stink',
           'healing_machine': 'heal', 'ink_pump': 'ink'}

def frame(n, kind):
    small = brut(n, kind).resize((64, 64), Image.NEAREST)   # 1 art px = 2 px of the 32 drawing
    canvas = Image.new('RGBA', (96, 96), (0, 0, 0, 0))
    canvas.alpha_composite(small, (16, 92 - 63))
    return canvas

def main():
    os.makedirs(OUT, exist_ok=True)
    for wid, kind in WEAPONS.items():
        for n in range(1, 8):
            path = os.path.join(OUT, f'{wid}_{n}.png')
            if wid == 'boom_hammer' and os.path.exists(path) and '--force' not in sys.argv:
                continue   # Art's own (art/handoff/goblin-weapons), never redrawn
            frame(n, kind).convert('P', palette=Image.ADAPTIVE, colors=64).save(path, optimize=True)
            print(path)

if __name__ == '__main__':
    main()
