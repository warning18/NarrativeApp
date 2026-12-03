#!/usr/bin/env python3
"""F8 strips (option A and option C) from real fight frames, 360 x 780.
Usage: make_strips.py <frames dir with o-NNN.png> <out dir>"""
import sys, os
from PIL import Image, ImageDraw, ImageFont

SRC, OUT = sys.argv[1], sys.argv[2]
W, H = 360, 780
S = 0.5
FB = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
FS = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20)


def load(n):
    return Image.open(os.path.join(SRC, f'o-{n:03d}.png')).convert('RGB')


def banner(f, text, y=330, w=300, red=True):
    ov = Image.new('RGBA', f.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    x0 = (W - w) // 2
    k = 14
    fill = (170, 24, 30, 235) if red else (30, 30, 36, 235)
    d.polygon([(x0 + k, y), (x0 + w, y), (x0 + w - k, y + 46), (x0, y + 46)], fill=fill)
    d.line([(x0 + k, y), (x0 + w, y), (x0 + w - k, y + 46), (x0, y + 46), (x0 + k, y)], fill=(240, 235, 220, 255), width=2)
    tw = d.textlength(text, font=FS)
    d.text(((W - tw) / 2, y + 12), text, fill=(250, 245, 230, 255), font=FS)
    return Image.alpha_composite(f.convert('RGBA'), ov).convert('RGB')


def pill(f, on):
    d = ImageDraw.Draw(f)
    x0, y0, x1, y1 = 232, 98, 350, 126
    d.rounded_rectangle((x0, y0, x1, y1), 14, fill=(170, 24, 30) if on else (30, 30, 36), outline=(240, 235, 220), width=2)
    d.text((x0 + 12, y0 + 5), 'FAST ' + ('ON' if on else 'OFF'), fill=(250, 245, 230), font=FB)
    return f


def ring(f, box):
    d = ImageDraw.Draw(f)
    d.rounded_rectangle(box, 6, outline=(255, 210, 90), width=3)
    return f


def strip(name, title, rows):
    fw, fh = int(W * S), int(H * S)
    pad = 6
    img = Image.new('RGB', (4 * fw + 5 * pad, len(rows) * (fh + 46) + 34), (24, 24, 28))
    d = ImageDraw.Draw(img)
    d.text((pad, 6), title, fill=(240, 235, 220), font=FB)
    y = 34
    for label, frames, caps in rows:
        d.text((pad, y), label, fill=(200, 60, 60) if label.startswith('PROP') else (160, 160, 170), font=FB)
        y += 22
        for i, f in enumerate(frames):
            x = pad + i * (fw + pad)
            img.paste(f.resize((fw, fh)), (x, y))
            d.rectangle((x, y + fh - 20, x + fw, y + fh), fill=(0, 0, 0))
            d.text((x + 4, y + fh - 19), caps[i], fill=(255, 255, 255), font=FB)
        y += fh + 24
    img.quantize(colors=64).save(os.path.join(OUT, name + '.png'), optimize=True)


os.makedirs(OUT, exist_ok=True)
r0, r1, r2, r3 = load(23), load(39), load(43), load(47)

# A: each round opens already rolled.
a0 = banner(r1.copy(), 'ROUND 2 - ROLLED', 300)
a1 = ring(r1.copy(), (232, 706, 352, 756))
strip('option-a-first-roll-automatic', 'F8 option A: each round opens already rolled (2.66 -> 1.66 taps a round)', [
    ('TODAY: Roll, then Confirm (2 taps, 3 with a reroll)',
     [r0, ring(r0.copy(), (106, 706, 224, 756)), ring(r1.copy(), (232, 706, 352, 756)), r2],
     ['round opens', 'TAP 1: Roll', 'TAP 2: Confirm', 'the foe answers']),
    ('PROPOSAL: the round opens with the die shown (Confirm or Reroll)',
     [a0, a1, r2, r3],
     ['opens rolled', 'TAP 1: Confirm', 'the foe answers', 'next: opens rolled']),
])

# C: fast rounds on easy fights.
c0 = pill(r0.copy(), False)
c1 = banner(pill(r1.copy(), True), 'FAST - ROUND 2', 330)
c2 = banner(pill(r2.copy(), True), 'FAST - ROUND 3', 330)
c3 = banner(pill(r3.copy(), True), 'FAST STOPPED: HP < 50%', 330, w=340)
strip('option-c-fast-rounds', 'F8 option C: fast rounds on easy fights (a stop beat when it gets dangerous)', [
    ('PROPOSAL: a pill on the fight screen; on, the bot plays each round',
     [c0, c1, c2, c3],
     ['FAST off: as today', 'on: round 2 plays', 'on: round 3 plays', 'stops: take over']),
])
print('ok')
