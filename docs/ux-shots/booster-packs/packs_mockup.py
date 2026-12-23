"""Booster-pack mock-ups for the Tower's pouch step (board only, no wiring).

Three versions: foil, dark waxed paper with an ink print, and waxed with a
torn corner showing a card. Each in the four loot kinds' colours and one
clan's, closed, half torn and with cards sliding out. Drawn at art pixels,
shown at 2x.
"""
from PIL import Image, ImageDraw, ImageFont
import math, os

D = os.path.dirname(os.path.abspath(__file__))
REPO = '/tmp/claude-0/s/340332922919/scratchpad/wtap'

def hx(s):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)

INK = hx('090A14')
INK2 = hx('10141F')
DARK = hx('151D28')
DARK2 = hx('202E37')
SLATE = hx('394A50')
CREAM = hx('E7D5B3')
CREAM2 = hx('D7B594')
PAPER = hx('EBEDE9')
WHITE = hx('FFF6E0')
GOLDHI = hx('F2C14E')

# Ramps: darkest .. lightest (Apollo).
RAMPS = {
    'gear': ['172038', '253A5E', '3C5E8B', '4F8FBA', '73BED3', 'A4DDDB'],
    'supplies': ['19332D', '25562E', '468232', '75A743', 'A8CA58', 'D0DA91'],
    'purse': ['341C27', '602C2C', '884B2B', 'BE772B', 'DE9E41', 'E8C170'],
    'gamble': ['241527', '411D31', '752438', 'A53030', 'CF573C', 'DA863E'],
    'crows': ['241527', '402751', '7A367B', 'A23E8C', 'C65197', 'DF84A5'],
}
RAMPS = {k: [hx(c) for c in v] for k, v in RAMPS.items()}

EMB = {
    'gear': 'tower_cards/emblem_loot_equipment.png',
    'supplies': 'tower_cards/emblem_loot_item.png',
    'purse': 'tower_cards/emblem_loot_money.png',
    'gamble': 'tower_cards/gamble_bright.png',
}


def emblem(kind, w):
    if kind == 'gamble':
        im = Image.new('RGBA', (14, 20), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        q = ['..XXXXXXXX..', '.XXXXXXXXXX.', 'XXX......XXX', 'XXX......XXX', '.........XXX',
             '........XXX.', '......XXXX..', '.....XXX....', '.....XXX....', '.....XXX....',
             '............', '.....XXX....', '.....XXX....']
        for y, row in enumerate(q):
            for x, c in enumerate(row):
                if c == 'X':
                    d.point((x + 1, y + 3), fill=(30, 20, 30, 255))
        k = max(1, round(w / 14 / 1.4))
        return im.resize((im.width * k, im.height * k), Image.NEAREST)
    if kind == 'crows':
        b = Image.open(f'{REPO}/assets/visuals/banners/clan_crows.png').convert('RGBA')
        b = b.crop((8, 14, 56, 112))
        h = round(b.height * w / b.width)
        return b.resize((w, h), Image.NEAREST)
    im = Image.open(f'{REPO}/assets/visuals/{EMB[kind]}').convert('RGBA')
    bb = im.getbbox()
    im = im.crop(bb)
    h = round(im.height * w / im.width)
    return im.resize((w, h), Image.NEAREST)


def silhouette(im, col):
    out = Image.new('RGBA', im.size, (0, 0, 0, 0))
    px = im.load()
    po = out.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            lum = (r * 3 + g * 5 + b * 2) / 10
            if a > 100 and lum < 200:
                # Two tones of ink: the print, and its lit edge.
                po[x, y] = col if lum < 150 else tuple(min(255, c + 40) for c in col[:3]) + (255,)
    return out


def body_edges(w, h, top, bot, bulge):
    """Left/right x of the swollen body at each row (art px)."""
    rows = {}
    for y in range(top, h - bot):
        t = (y - top) / max(1, (h - bot - top - 1))
        b = bulge * math.sin(math.pi * t)
        rows[y] = (round(2 - b), round(w - 3 + b))
    return rows


def crimp(d, y0, y1, x0, x1, light, dark, teeth_down):
    """A crimped seal: vertical ridges, a zigzag outer edge."""
    for x in range(x0, x1 + 1):
        col = light if (x // 2) % 2 == 0 else dark
        d.line([(x, y0), (x, y1)], fill=col)
    # zigzag outer edge, 2 px teeth
    for x in range(x0, x1 + 1):
        tooth = (x % 4) in (0, 1)
        if teeth_down:
            if not tooth:
                d.point((x, y1), fill=(0, 0, 0, 0))
        else:
            if not tooth:
                d.point((x, y0), fill=(0, 0, 0, 0))


def pack(kind, version, state, w=40, h=76):
    """One pack at art px. version: foil | wax | window. state: closed | torn | open."""
    R = RAMPS[kind]
    im = Image.new('RGBA', (w, h + 24), (0, 0, 0, 0))  # room above for cards
    oy = 24
    d = ImageDraw.Draw(im)
    ct, cb = 7, 6  # crimp heights
    rows = body_edges(w, h, ct, cb, 2.4)
    foil = version == 'foil'
    for y, (l, r) in rows.items():
        for x in range(l, r + 1):
            u = (x - l) / max(1, r - l)
            # the swollen shape: dark at the sides, lit a third of the way in
            if foil:
                s_ = ((x + y * 0.55) % 30)
                if s_ < 2:
                    c = R[5]
                elif s_ < 4:
                    c = R[4]
                elif u < 0.08 or u > 0.92:
                    c = R[1]
                elif 0.22 < u < 0.34:
                    c = R[4]
                elif u < 0.6:
                    c = R[3]
                else:
                    c = R[2]
            else:
                if u < 0.08 or u > 0.92:
                    c = INK2
                elif 0.22 < u < 0.30:
                    c = SLATE
                elif 0.16 < u < 0.42:
                    c = DARK2
                else:
                    c = DARK
            d.point((x, oy + y), fill=c)
        d.point((l - 1, oy + y), fill=INK)
        d.point((r + 1, oy + y), fill=INK)
    # crimps (lighter than the body, ridged)
    ltop = rows[ct][0] - 1
    rtop = rows[ct][1] + 1
    cl, cd = (R[4], R[2]) if foil else (R[3], R[1])
    if state == 'closed':
        crimp(d, oy, oy + ct - 1, ltop, rtop, cl, cd, teeth_down=False)
    elif state == 'torn':
        # the strip torn along its line from the left; its loose end curls up
        tear = int((rtop - ltop) * 0.55)
        for x in range(ltop, rtop + 1):
            if x - ltop < tear:
                # torn off: a ragged white paper edge on the body's top
                d.point((x, oy + ct - 1 + (x % 3 == 0)), fill=CREAM2)
            else:
                crimp_col = cl if (x // 2) % 2 == 0 else cd
                lift = max(0, (x - ltop - tear)) // 3
                d.line([(x, oy - 1 - lift), (x, oy + ct - 2 - lift)], fill=crimp_col)
                d.point((x, oy + ct - 1 - lift), fill=INK)
        # dark mouth begins on the torn side
        d.line([(ltop + 2, oy + ct), (ltop + tear - 1, oy + ct)], fill=INK)
    else:  # open: the strip gone, the mouth dark, cards rising
        d.rectangle([ltop + 1, oy + ct - 2, rtop - 1, oy + ct], fill=INK)
        for x in range(ltop, rtop + 1):
            d.point((x, oy + ct - 3 + (x % 3 == 0)), fill=CREAM2)
    # bottom crimp
    lb = rows[h - cb - 1][0] - 1
    rb = rows[h - cb - 1][1] + 1
    crimp(d, oy + h - cb, oy + h - 1, lb, rb, cl, cd, teeth_down=True)
    # crimp outlines
    d.line([(ltop, oy + ct - 1 + (state == 'open')), (rtop, oy + ct - 1 + (state == 'open'))], fill=INK) if state == 'closed' else None
    d.line([(lb, oy + h - cb), (rb, oy + h - cb)], fill=INK)
    # the print: the kind's emblem
    ew = 26 if kind != 'crows' else 26
    em = emblem(kind, ew)
    if not foil:
        em = silhouette(em, R[4])
    ex = (w - em.width) // 2
    ey = oy + ct + (h - ct - cb - em.height) // 2 + (2 if kind != 'crows' else 0)
    if foil:
        # a cream oval behind the art, as packs carry
        d.ellipse([ex - 3, ey - 4, ex + em.width + 2, ey + em.height + 3], fill=CREAM, outline=INK)
    im.alpha_composite(em, (ex, ey))
    # a thin band across the lower body (the brand strip), no words
    by = h - cb - 9
    d.line([(rows[by][0], oy + by), (rows[by][1], oy + by)], fill=R[4] if not foil else WHITE)
    d.line([(rows[by + 2][0], oy + by + 2), (rows[by + 2][1], oy + by + 2)], fill=R[2] if not foil else R[5])
    # torn corner / window (version 3): a card's corner shows
    if version == 'window':
        cx0, cy0 = w - 15, oy + ct
        for yy in range(0, 12):
            for xx in range(0, 12 - yy):
                x, y = cx0 + 3 + xx + yy // 2, cy0 + yy
                if x <= rows.get(y - oy, (0, w))[1]:
                    d.point((x, y), fill=CREAM if (xx + yy) > 2 else CREAM2)
        # the card's own border line and the torn paper lip
        d.line([(cx0 + 4, cy0 + 2), (cx0 + 12, cy0 + 2)], fill=hx('AD7757'))
        d.line([(cx0 + 4, cy0 + 2), (cx0 + 4 + 5, cy0 + 9)], fill=hx('AD7757'))
        for k in range(12):
            d.point((cx0 + 3 + k, cy0 + 12 - k), fill=PAPER if k % 2 else CREAM2)
    # cards sliding out (open)
    if state == 'open':
        cw, chh = 20, 28
        for i, (dx, rise) in enumerate([(-7, 14), (0, 20), (7, 12)]):
            x0 = w // 2 - cw // 2 + dx
            y0 = oy + ct - rise
            d.rectangle([x0, y0, x0 + cw, y0 + chh], fill=CREAM, outline=INK)
            d.rectangle([x0 + 2, y0 + 2, x0 + cw - 2, y0 + chh - 2], outline=hx('AD7757'))
            d.rectangle([x0 + 6, y0 + 7, x0 + cw - 6, y0 + 14], fill=R[3])
        # the mouth's front lip over the cards
        d.rectangle([ltop + 1, oy + ct - 1, rtop - 1, oy + ct + 1], fill=R[1] if not foil else R[2])
        d.line([(ltop, oy + ct + 2), (rtop, oy + ct + 2)], fill=INK)
    return im


def big(im, s=2):
    return im.resize((im.width * s, im.height * s), Image.NEAREST)


def screen_with(packs_by_rect, base, extra=None):
    scr = Image.open(base).convert('RGBA')
    for (cx, bottom), p in packs_by_rect:
        p2 = big(p)
        scr.alpha_composite(p2, (int(cx - p2.width / 2), int(bottom - p2.height)))
    return scr


def label(img, text, xy, size=13, col=(235, 237, 233, 255)):
    d = ImageDraw.Draw(img)
    try:
        f = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', size)
    except Exception:
        f = ImageFont.load_default()
    d.text(xy, text, fill=col, font=f)


def main():
    bare = f'{D}/en/01-bare_0_f1.png'
    today = f'{D}/en/01-pouch_0_f1.png'
    # slot centres and bottoms (the cards' rects on the real screen)
    slots = [(110, 334), (197, 334), (284, 334)]
    versions = [('foil', '1 Foil'), ('wax', '2 Waxed ink'), ('window', '3 Waxed, torn corner')]
    W = 360
    cols = 4
    panel_h = 470
    sheet = Image.new('RGBA', (W * cols + 40 * (cols + 1), panel_h + 60 + 360 * 3 + 40), hx('10141F'))
    # top row: today + three versions on the real screen (cropped to 470)
    shots = [Image.open(today).convert('RGBA')]
    for v, _ in versions:
        shots.append(screen_with([(s, pack(k, v, 'closed', w=36, h=76)) for s, k in zip(slots, ['gear', 'supplies', 'purse'])], bare))
    names = ['Today'] + [n for _, n in versions]
    for i, (s, n) in enumerate(zip(shots, names)):
        x = 40 + i * (W + 40)
        sheet.alpha_composite(s.crop((0, 0, W, panel_h)), (x, 30))
        label(sheet, n, (x, 8), 15)
    # rows: per version, the five colours closed, then gear torn and open
    y = panel_h + 90
    for v, n in versions:
        label(sheet, f'{n}: Gear, Supplies, Purse, Gamble, a clan (large); then torn and open', (40, y - 40), 14)
        x = 40
        for k in ['gear', 'supplies', 'purse', 'gamble']:
            p = big(pack(k, v, 'closed'))
            sheet.alpha_composite(p, (x, y + 300 - p.height))
            x += p.width + 14
        cp = big(pack('crows', v, 'closed', w=46, h=104))
        sheet.alpha_composite(cp, (x, y + 300 - cp.height))
        x += cp.width + 40
        for st in ['closed', 'torn', 'open']:
            p = big(pack('gear', v, st))
            sheet.alpha_composite(p, (x, y + 300 - p.height))
            label(sheet, st, (x + 30, y + 302), 12)
            x += p.width + 14
        y += 360
    out = sheet.resize((sheet.width, sheet.height), Image.NEAREST)
    out.save(f'{D}/booster_board.png')
    print(out.size)


if __name__ == '__main__':
    main()
