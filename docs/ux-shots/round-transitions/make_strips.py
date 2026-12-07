#!/usr/bin/env python3
"""Frame strips for docs/proposals/tower-transitions-ux.md.

Input: real frames captured by test/ux_tower_transitions_*_test.dart
(UX_SHOTS=<dir>, 360 x 780, at 0 / 150 / 300 / 600 ms after the tap).
Output: one picture per move, two rows: today (real frames) and the
proposal (a mock-up composed from the same real frames, not the app).
Usage: make_strips.py <frames dir> <out dir>
"""
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageChops

SRC, OUT = sys.argv[1], sys.argv[2]
W, H = 360, 780
S = 0.5
TS = [0, 150, 300, 600]
FONT = None
for p in ('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',):
    if os.path.exists(p):
        FONT = ImageFont.truetype(p, 15)


def load(n):
    return Image.open(os.path.join(SRC, n + '.png')).convert('RGB')


def blend(a, b, t):
    return Image.blend(a, b, max(0, min(1, t)))


def ease(t):
    t = max(0, min(1, t))
    return t * t * (3 - 2 * t)


def paste_scaled(dst, im, box, alpha=1.0):
    x0, y0, x1, y1 = [int(v) for v in box]
    if x1 - x0 < 2 or y1 - y0 < 2:
        return
    r = im.resize((x1 - x0, y1 - y0))
    if alpha < 1:
        base = dst.crop((x0, y0, x1, y1))
        r = Image.blend(base, r, alpha)
    dst.paste(r, (x0, y0))


def strip(name, title, today, proposal, notes, labels=None):
    fw, fh = int(W * S), int(H * S)
    pad = 6
    label_h = 20
    rows = [("TODAY (real frames)", today), ("PROPOSAL (mock-up from real frames)", proposal)]
    img = Image.new('RGB', (4 * fw + 5 * pad, 2 * (fh + label_h * 2 + pad) + 30), (24, 24, 28))
    d = ImageDraw.Draw(img)
    d.text((pad, 6), title, fill=(240, 235, 220), font=FONT)
    y = 30
    for label, frames in rows:
        d.text((pad, y), label, fill=(200, 60, 60) if 'PROP' in label else (160, 160, 170), font=FONT)
        y += label_h
        for i, f in enumerate(frames):
            x = pad + i * (fw + pad)
            img.paste(f.resize((fw, fh)), (x, y))
            d.rectangle((x, y + fh - 20, x + (70 if labels else 52), y + fh), fill=(0, 0, 0))
            d.text((x + 4, y + fh - 19), (labels[i] if labels else f"{TS[i]} ms"), fill=(255, 255, 255), font=FONT)
        y += fh + label_h + pad - label_h
    img = img.convert('RGB').quantize(colors=64, method=Image.Quantize.MEDIANCUT).convert('P')
    img.save(os.path.join(OUT, name + '.png'), optimize=True)


def real(prefix):
    return [load(f'{prefix}-{t}') for t in TS]


os.makedirs(OUT, exist_ok=True)

# S1: start -> floor. Today a loading wait; proposal: the floor's frame (rail,
# header, snow) is up at once, its content fades in.
start = load('b-start-to-floor-0')
floor = load('c-floor-to-fight-0')
rail = floor.crop((0, 60, 52, H))
fr = []
for t in TS:
    p = ease(t / 300)
    f = blend(start, floor, p * 0.9 if t < 300 else 1.0)
    if 0 < t < 300:
        paste_scaled(f, rail, (-52 * (1 - p), 60, -52 * (1 - p) + 52, H))
    fr.append(f)
strip('s1-start-to-floor', '1. Start screen -> floor: the loading wait', real('b-start-to-floor'), fr, '')

# S2: door taken -> its step. Today a hard swap; proposal: the chosen door
# card grows into the step's header, the other doors fade.
picked = load('g-doors-picked')
after = load('g-door-take-600')
card = picked.crop((20, 245, 345, 400))
fr = [picked]
for t in TS[1:]:
    p = ease(t / 320)
    f = blend(picked, after, p if t >= 300 else p * 0.55)
    top = 245 + (95 - 245) * p
    paste_scaled(f, card, (20, top, 345, top + 155 * (1 - 0.4 * p)), alpha=1 - p * 0.9)
    fr.append(f)
fr[3] = after
strip('s2-door-to-step', '2. Door taken -> its step: the door opens into it', real('g-door-take'), fr, '')

# S3: pre-fight card -> fight board. Proposal: the board rises out of the card.
pre = load('c-floor-to-fight-600')
board = load('d-prefight-to-board-600')
fr = [pre]
for t in TS[1:]:
    p = ease(t / 280)
    f = pre.copy()
    f = blend(pre, board, p) if p > 0 else f
    top = board.crop((0, 60, W, 400))
    bot = board.crop((0, 400, W, H))
    # slide the two halves in from above / below as they fade up
    paste_scaled(f, top, (0, 60 - 120 * (1 - p), W, 400 - 120 * (1 - p)), alpha=p)
    paste_scaled(f, bot, (0, 400 + 120 * (1 - p), W, H + 120 * (1 - p)), alpha=p)
    fr.append(f)
fr[3] = board
strip('s3-prefight-to-board', '3. Pre-fight card -> fight board: the board rises out of the card', real('d-prefight-to-board'), fr, '')

# S4: floor -> pre-fight route. An ink wipe, header carried over.
fl = load('c-floor-to-fight-0')
pf = load('c-floor-to-fight-600')
fr = []
import random
random.seed(3)
edge = [random.randint(-14, 14) for _ in range(H // 6 + 2)]
for t in TS:
    p = ease(t / 260)
    f = fl.copy()
    if p > 0:
        x = int(p * (W + 40)) - 20
        m = Image.new('L', (W, H), 0)
        md = ImageDraw.Draw(m)
        for j in range(0, H, 6):
            md.rectangle((0, j, x + edge[j // 6], j + 6), fill=255)
        f = Image.composite(pf, fl, m)
        ImageDraw.Draw(f).rectangle((0, 0, W, 56), fill=None)
    fr.append(f)
strip('s4-floor-to-fight-wipe', '4. Floor -> fight: one ink wipe instead of the default route', real('c-floor-to-fight'), fr, '')

# S5: pouch chosen -> its cards. Proposal: the pouch opens, cards fan out.
pf0 = load('h-spoils-floor')
op = load('h-pouch-opened')
pouch = pf0.crop((158, 125, 255, 315))
fr = [pf0]
for t in TS[1:]:
    p = ease(t / 320)
    f = blend(pf0, op, p * 0.8)
    s = 1 + 0.5 * p
    cx, cy = 206, 220
    paste_scaled(f, pouch, (cx - 48 * s, cy - 95 * s, cx + 48 * s, cy + 95 * s), alpha=1 - p)
    fr.append(f)
fr[3] = op
strip('s5-pouch-opens', '5. Pouch chosen -> its cards: it opens, it does not swap', real('h-pouch-pick'), fr, '')

# S6: card taken -> flies to a tab.
hp = load('h-card-picked')
nxt = load('h-spoils-after')
chip = hp.crop((100, 230, 250, 420))
fr = [hp]
tab = (275, 45)
for t in TS[1:]:
    p = ease(t / 380)
    f = blend(hp, nxt, 0.0 if p < 1 else 1.0)
    cx = 175 + (tab[0] - 175) * p
    cy = 325 + (tab[1] - 325) * p
    s = 1 - 0.8 * p
    paste_scaled(f, chip, (cx - 75 * s, cy - 95 * s, cx + 75 * s, cy + 95 * s))
    dd = ImageDraw.Draw(f)
    if p > 0.5:
        dd.rounded_rectangle((258, 28, 300, 66), 6, outline=(255, 210, 90), width=3)
    fr.append(f)
strip('s6-card-flies-to-tab', '6. Card taken -> it flies to the Stats / Gear / Dice tab it changed', real('h-card-pick'), fr, '')

# S9: death -> end screen. The floor number carries over, the floor ashes out.
fl = load('i-end-floor')
en = load('i-end-after')
fr = []
for t in TS:
    p = ease(t / 360)
    f = blend(fl, en, p)
    if 0 < t < 600:
        dim = Image.new('RGB', (W, H), (10, 10, 12))
        f = blend(f, dim, 0.35 * (1 - abs(2 * p - 1)))
        dd = ImageDraw.Draw(f)
        big = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 70)
        dd.text((W // 2 - 20, 150 + 40 * p), '7', fill=(230, 225, 210), font=big)
    fr.append(f)
strip('s9-death-to-end', '9. Death / top -> end screen: the floor number carries over', real('i-end'), fr, '')



def banner(f, text, y=300, a=1.0, w=300):
    ov = Image.new('RGBA', f.size, (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    x0 = (W - w) // 2
    k = 14
    od.polygon([(x0 + k, y), (x0 + w, y), (x0 + w - k, y + 46), (x0, y + 46)], fill=(170, 24, 30, int(235 * a)))
    od.line([(x0 + k, y), (x0 + w, y), (x0 + w - k, y + 46), (x0, y + 46), (x0 + k, y)], fill=(240, 235, 220, int(255 * a)), width=2)
    bf = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20)
    tw = od.textlength(text, font=bf)
    od.text(((W - tw) / 2, y + 11), text, fill=(250, 245, 230, int(255 * a)), font=bf)
    return Image.alpha_composite(f.convert('RGBA'), ov).convert('RGB')


def realn(names):
    return [load(n) for n in names]


# S7: Level Up. Today: loader wait, then a cream full screen; proposal: a sheet
# rises over the floor, the floor stays visible under a dim.
cards = load('h-spoils-after')
lvl = load('j-levelup-now')
fr = []
for t in TS:
    p = ease(t / 300)
    f = blend(cards, Image.new('RGB', (W, H), (0, 0, 0)), 0.45 * p)
    off = int(H * 0.15 + (H * (1 - 0.15)) * (1 - p))
    sheet = lvl.crop((0, 0, W, H))
    f.paste(sheet.crop((0, 0, W, H - off)), (0, off))
    fr.append(f)
fr[0] = cards
strip('s7-level-up', '7. Floor cleared -> Level Up (a pick is owed)',
      realn(['j-levelup-in-0', 'j-levelup-in-300', 'j-levelup-in-600', 'j-levelup-now']), fr, '',
      labels=['0 ms', '300 ms', '600 ms', 'shown'])

# S8: Confirm -> the next step (the same swap serves the gear question).
a = load('k-gear-spoils')
b = load('k-gear-confirm-600')
fr = [a]
for t in TS[1:]:
    p = ease(t / 240)
    f = blend(a, b, p)
    # the new step rises 24 px as it fades in
    nb = b.crop((0, 60, W, H))
    paste_scaled(f, nb, (0, 60 + 24 * (1 - p), W, H + 24 * (1 - p)), alpha=p)
    fr.append(f)
fr[3] = b
strip('s8-confirm-to-next-step', '8. Confirm -> the next step (the gear question is built the same way)',
      real('k-gear-confirm'), fr, '')

# S10: the fight after the roll: enemy turn.
t_now = realn(['o-016', 'o-017', 'o-019', 'o-023'])
fr = []
for i, f in enumerate(t_now):
    a_ = [0.0, 1.0, 1.0, 0.0][i]
    fr.append(banner(f, "THE CHOIR STRIKES", 330, a_) if a_ else f)
strip('s10-enemy-turn', '10. Fight: your hit lands, the foe answers (150, 300, 600 and 1200 ms)',
      t_now, fr, '', labels=['150 ms', '300 ms', '750 ms', '1200 ms'])

# S10b: a foe falling, victory.
k_now = realn(['o-064', 'o-066', 'o-069', 'o-072'])
fr = []
for i, f in enumerate(k_now):
    a_ = [0.0, 1.0, 1.0, 0.0][i]
    fr.append(banner(f, "THE FOE FALLS", 330, a_) if a_ else f)
strip('s10b-foe-falls', '10b. Fight: the last blow, the foe falls, Victory',
      k_now, fr, '', labels=['150 ms', '450 ms', '900 ms', '1350 ms'])

# S12: climb 10 -> 11, a new band (Lower Stairs -> Middle Halls).
spo = load('m-climb-take-600')
c0, c1, c3 = load('m-climb-confirm-0'), load('m-climb-confirm-150'), load('m-climb-confirm-600')
fr = [spo]
for t in TS[1:]:
    p = ease(t / 500)
    f = blend(spo, c3, p)
    if 0 < t < 600:
        f = banner(f, "FLOOR 11 - THE MIDDLE HALLS", 120, 1 - abs(2 * p - 1), w=330)
    fr.append(f)
fr[3] = c3
strip('s12-climb-floor-11', '12. The climb: Confirm on floor 10 -> floor 11, a new band, a new sky',
      real('m-climb-confirm'), fr, '')

# S13: end screen -> marks shop: a sheet slides in, the end card stays.
e0 = load('n-end-to-marks-0')
sh = load('n-marks-shop')
fr = []
for t in TS:
    p = ease(t / 260)
    f = blend(e0, Image.new('RGB', (W, H), (0, 0, 0)), 0.4 * p)
    off = int(W * (1 - p))
    f.paste(sh.crop((0, 0, W - off, H)), (off, 0)) if off < W else None
    fr.append(f)
fr[0] = e0
strip('s13-end-to-marks', '13. End screen -> marks shop: a sheet, not a new screen',
      real('n-end-to-marks'), fr, '')

# S14: resume after a kill.
st = load('b-start-to-floor-0')
kill = load('p-kill-start')
fr = []
for i, t in enumerate(TS):
    f = st.copy()
    if i == 0:
        fr.append(f)
        continue
    a_ = ease(t / 300)
    f = blend(st, Image.new('RGB', (W, H), (0, 0, 0)), 0.5 * a_)
    f = banner(f, "YOU LEFT THE FIGHT", 230, a_, w=320)
    dd = ImageDraw.Draw(f)
    ft = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 14)
    dd.text((50, 290), "Floor 4. It counts as lost.", fill=(240, 235, 220), font=ft)
    dd.rounded_rectangle((90, 340, 270, 380), 4, fill=(170, 24, 30))
    dd.text((120, 351), "See what you earned", fill=(250, 245, 230), font=ft)
    fr.append(f)
strip('s14-resume-after-kill', '14. Tower after the app was killed in a fight',
      [load('a-menu'), kill, kill, kill], fr, '', labels=['menu', 'tap Tower', 'lands here', 'lands here'])

# S15: defeat inside the fight.
import glob
fs = sorted(glob.glob(os.path.join(SRC, 'b-[0-9][0-9][0-9].png')))[-24:]
d_now = [Image.open(fs[i]).convert('RGB') for i in (0, 2, 5, 23)]
fr = []
for i, f in enumerate(d_now):
    a_ = [0.0, 0.6, 1.0, 1.0][i]
    if a_:
        g = blend(f, Image.new('RGB', (W, H), (14, 10, 10)), 0.35 * a_)
        g = banner(g, "YOU FALL ON FLOOR 10", 330, a_, w=330)
        fr.append(g)
    else:
        fr.append(f)
strip('s15-defeat-in-fight', '15. Fight: the hero falls; today a single red "Face what comes" button',
      d_now, fr, '', labels=['150 ms', '450 ms', '900 ms', '3600 ms'])
print('ok')
