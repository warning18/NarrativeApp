"""Medieval card packs for the Tower's pouch step (board only, no wiring).

The user: "not shiny, more medieval like", still a sealed pack that holds
cards. A: a parchment packet folded round the cards like a letter, a wax
seal in the kind's colour with its emblem, the cards' edges at the top.
B: a deck wrapped in dyed cloth, tied with a cord and a metal clasp, the
cards showing at both ends. C: a woodcut-printed paper wrapper, ink border,
a big emblem, a paper band in the kind's colour. Drawn at art pixels, shown
at 2x, Apollo palette.
"""
from PIL import Image, ImageDraw
import os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from packs import (hx, RAMPS, emblem, big, label, D)  # noqa: E402

INK = hx('090A14')
INK2 = hx('151D28')
P0 = hx('E7D5B3')   # parchment
P1 = hx('D7B594')
P2 = hx('C09473')
P3 = hx('AD7757')
P4 = hx('7A4841')
P5 = hx('4D2B32')
WHITE = hx('FFF6E0')
STEEL = [hx('394A50'), hx('577277'), hx('819796'), hx('A8B5B2'), hx('C7CFCC')]
CORD = [hx('602C2C'), hx('884B2B'), hx('BE772B')]


def ink_emblem(kind, w, col):
    """The kind's emblem as a one-colour print (its dark strokes)."""
    em = emblem(kind, w)
    out = Image.new('RGBA', em.size, (0, 0, 0, 0))
    a, b = em.load(), out.load()
    for y in range(em.height):
        for x in range(em.width):
            r, g, bb, al = a[x, y]
            if al > 100 and (r * 3 + g * 5 + bb * 2) / 10 < 170:
                b[x, y] = col
    return out


def cards_edges(d, x0, x1, ytop, n=3, step=2):
    """The edges of a few cards standing out of a packet's top."""
    for i in range(n):
        y = ytop + i * step
        dx = (i - 1) * 1
        d.rectangle([x0 + dx, y, x1 + dx, y + 3], fill=WHITE, outline=P4)


def rising_cards(d, cx, ytop, w=18, h=26, colour=None):
    for dx, rise in [(-7, 4), (0, 10), (7, 2)]:
        x0 = cx - w // 2 + dx
        y0 = ytop - rise
        d.rectangle([x0, y0, x0 + w, y0 + h], fill=WHITE, outline=INK)
        d.rectangle([x0 + 2, y0 + 2, x0 + w - 2, y0 + h - 2], outline=P3)
        if colour:
            d.rectangle([x0 + 5, y0 + 6, x0 + w - 5, y0 + 12], fill=colour)


def packet_a(kind, state, w=38, h=74):
    """A: parchment folded like a letter, a wax seal."""
    R = RAMPS[kind]
    im = Image.new('RGBA', (w, h + 26), (0, 0, 0, 0))
    oy = 26
    d = ImageDraw.Draw(im)
    top = oy + 6
    # cards' edges peeking above the packet (closed and torn)
    if state != 'open':
        cards_edges(d, 6, w - 7, oy + 1)
    # the packet body
    d.rectangle([1, top, w - 2, oy + h - 2], fill=P0, outline=P5)
    # paper grain and age: a darker edge band, a few spots
    for y in range(top + 1, oy + h - 2):
        d.point((2, y), fill=P1)
        d.point((w - 3, y), fill=P2)
    for (x, y) in [(6, top + 40), (w - 9, top + 52), (11, top + 58), (w - 13, top + 30)]:
        d.point((x, y), fill=P1)
    # folds: the two side flaps meeting below the seal, and the bottom fold
    mid = w // 2
    d.line([(2, oy + h - 3), (mid, top + 30)], fill=P2)
    d.line([(w - 3, oy + h - 3), (mid, top + 30)], fill=P2)
    d.line([(3, oy + h - 3), (mid, top + 31)], fill=P1)
    # the kind's coloured edge (a dyed thread along the bottom)
    d.line([(2, oy + h - 5), (w - 3, oy + h - 5)], fill=R[3])
    d.line([(2, oy + h - 4), (w - 3, oy + h - 4)], fill=R[2])
    # the top flap folded down over the front, to the seal
    fy = top + 24
    if state == 'closed':
        d.polygon([(1, top), (w - 2, top), (mid, fy)], fill=P1, outline=P5)
        d.line([(3, top + 1), (mid, fy - 2)], fill=P0)
    elif state == 'torn':
        # the flap lifts, the seal broken in two halves
        d.polygon([(1, top), (w - 2, top), (mid + 2, top - 14)], fill=P1, outline=P5)
    else:
        d.polygon([(1, top), (w - 2, top), (mid, top - 18)], fill=P2, outline=P5)
        d.rectangle([3, top - 1, w - 4, top + 1], fill=P4)
    # the wax seal
    sr = 8
    sx, sy = mid, fy - 1
    if state == 'closed':
        d.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=R[2], outline=R[0])
        d.ellipse([sx - sr + 2, sy - sr + 2, sx + sr - 2, sy + sr - 2], outline=R[3])
        # drips of wax
        d.point((sx - sr + 1, sy + sr), fill=R[2])
        d.point((sx + sr - 2, sy + sr + 1), fill=R[2])
        em = ink_emblem(kind, 10, R[0])
        im.alpha_composite(em, (sx - em.width // 2, sy - em.height // 2))
        d.point((sx - 4, sy - 5), fill=R[4])
    elif state == 'torn':
        # two halves, one on the flap, one on the body
        d.pieslice([sx - sr, sy - sr, sx + sr, sy + sr], 90, 270, fill=R[2], outline=R[0])
        d.pieslice([sx - sr + 4, sy - sr - 12, sx + sr + 4, sy + sr - 12], 270, 90, fill=R[2], outline=R[0])
    if state == 'open':
        rising_cards(d, mid, top - 4, colour=R[3])
        # the body's front lip over the cards
        d.rectangle([1, top + 2, w - 2, top + 6], fill=P0, outline=P5)
    # a big emblem low on the packet, printed faint in the kind's colour
    em = ink_emblem(kind, 18, R[3])
    im.alpha_composite(em, (mid - em.width // 2, oy + h - 8 - em.height - 8))
    return im


def packet_b(kind, state, w=38, h=74):
    """B: a deck wrapped in dyed cloth, a cord and a clasp."""
    R = RAMPS[kind]
    im = Image.new('RGBA', (w, h + 26), (0, 0, 0, 0))
    oy = 26
    d = ImageDraw.Draw(im)
    deck_top, deck_bot = oy + 4, oy + h - 2
    # the deck: card edges in layers at both ends
    if state != 'open':
        d.rectangle([5, deck_top, w - 6, deck_bot], fill=WHITE, outline=P4)
        for y in range(deck_top + 2, deck_top + 12, 2):
            d.line([(6, y), (w - 7, y)], fill=P2)
        for y in range(deck_bot - 11, deck_bot - 1, 2):
            d.line([(6, y), (w - 7, y)], fill=P2)
    # the cloth round the middle
    c0, c1 = oy + 14, oy + h - 14
    if state == 'closed':
        x0, x1 = 2, w - 3
    elif state == 'torn':
        x0, x1 = 0, w - 1   # loosened: it bellies out
    else:
        x0, x1 = None, None
    if x0 is not None:
        for y in range(c0, c1 + 1):
            for x in range(x0, x1 + 1):
                u = (x - x0) / (x1 - x0)
                weave = (x + y) % 2 == 0
                base = R[3] if 0.15 < u < 0.4 else R[2] if u < 0.85 else R[1]
                if weave and 0.15 < u < 0.4:
                    base = R[4]
                elif weave:
                    base = R[1] if base == R[2] else base
                d.point((x, y), fill=base)
        d.rectangle([x0, c0, x1, c1], outline=R[0])
        # folds of the cloth
        for fx in (x0 + 8, x1 - 9):
            d.line([(fx, c0 + 2), (fx + 1, c1 - 2)], fill=R[1])
    # the cord: around the waist and up the middle
    mid = w // 2
    if state == 'closed':
        d.line([(mid, deck_top - 1), (mid, deck_bot + 1)], fill=CORD[1])
        d.line([(mid + 1, deck_top - 1), (mid + 1, deck_bot + 1)], fill=CORD[0])
        cy = (c0 + c1) // 2 - 6
        d.line([(x0, cy), (x1, cy)], fill=CORD[1])
        d.line([(x0, cy + 1), (x1, cy + 1)], fill=CORD[0])
        # the metal clasp at the crossing
        d.rectangle([mid - 5, cy - 4, mid + 6, cy + 5], fill=STEEL[2], outline=INK)
        d.rectangle([mid - 3, cy - 2, mid + 4, cy + 3], fill=STEEL[1])
        d.point((mid - 4, cy - 3), fill=STEEL[4])
        d.point((mid - 3, cy - 3), fill=STEEL[3])
    elif state == 'torn':
        # untied: the cord's ends hang loose from the clasp
        cy = (c0 + c1) // 2 - 6
        d.rectangle([mid - 5, cy - 4, mid + 6, cy + 5], fill=STEEL[2], outline=INK)
        d.line([(mid - 5, cy + 5), (mid - 10, cy + 20)], fill=CORD[1])
        d.line([(mid + 6, cy + 5), (mid + 12, cy + 18)], fill=CORD[1])
        d.line([(mid - 10, cy + 20), (mid - 9, cy + 24)], fill=CORD[2])
    else:
        # open: the cloth spread under the cards, the cords loose
        d.polygon([(0, oy + h - 22), (w - 1, oy + h - 22), (w - 4, oy + h - 2), (3, oy + h - 2)],
                  fill=R[2], outline=R[0])
        for x in range(2, w - 3, 2):
            d.point((x, oy + h - 14), fill=R[3])
        d.line([(4, oy + h - 8), (w - 6, oy + h - 11)], fill=CORD[1])
        rising_cards(d, mid, oy + h - 30, colour=R[3])
    # the kind's emblem on the cloth, below the clasp, light thread
    if state != 'open':
        em = ink_emblem(kind, 16, R[5])
        im.alpha_composite(em, (mid - em.width // 2, c1 - em.height - 4))
    return im


def packet_c(kind, state, w=38, h=74):
    """C: a woodcut-printed paper wrapper with a coloured band."""
    R = RAMPS[kind]
    im = Image.new('RGBA', (w, h + 26), (0, 0, 0, 0))
    oy = 26
    d = ImageDraw.Draw(im)
    top = oy + 4
    mid = w // 2
    # the wrapper: aged paper, folded ends
    d.rectangle([1, top, w - 2, oy + h - 2], fill=P0, outline=P5)
    # folded top and bottom (the paper tucked over)
    if state == 'closed' or state == 'torn':
        d.polygon([(1, top), (w - 2, top), (w - 6, top + 5), (5, top + 5)], fill=P1, outline=P4)
    d.polygon([(1, oy + h - 2), (w - 2, oy + h - 2), (w - 6, oy + h - 7), (5, oy + h - 7)], fill=P1, outline=P4)
    # the woodcut ink border (double line, corner knots)
    d.rectangle([3, top + 7, w - 4, oy + h - 9], outline=INK2)
    d.rectangle([5, top + 9, w - 6, oy + h - 11], outline=P4)
    for (x, y) in [(3, top + 7), (w - 4, top + 7), (3, oy + h - 9), (w - 4, oy + h - 9)]:
        d.rectangle([x - 1, y - 1, x + 1, y + 1], fill=INK2)
    # hatching of the woodcut, top band
    for x in range(7, w - 7, 2):
        d.point((x, top + 11), fill=P3)
    # the big emblem, printed in ink
    em = ink_emblem(kind, 24, INK2)
    ey = top + 14
    im.alpha_composite(em, (mid - em.width // 2, ey))
    # the coloured paper band across the lower third
    by0 = oy + h - 26
    by1 = by0 + 9
    if state == 'closed':
        d.rectangle([0, by0, w - 1, by1], fill=R[3], outline=R[0])
        d.line([(1, by0 + 1), (w - 2, by0 + 1)], fill=R[4])
        d.line([(1, by1 - 1), (w - 2, by1 - 1)], fill=R[2])
        # a small printed mark on the band (the maker's stamp)
        d.rectangle([mid - 3, by0 + 3, mid + 3, by0 + 6], fill=R[1])
    elif state == 'torn':
        # the band torn through, its two ends curling off
        tear = mid + 2
        d.rectangle([0, by0, tear - 2, by1], fill=R[3], outline=R[0])
        d.polygon([(tear + 2, by0 - 3), (w - 1, by0 - 6), (w - 1, by1 - 6), (tear + 2, by1 - 2)],
                  fill=R[2], outline=R[0])
        for y in range(by0, by1 + 1, 2):
            d.point((tear - 1, y), fill=WHITE)
    else:
        # the band gone, the top unfolded, the cards out
        d.rectangle([2, top - 1, w - 3, top + 2], fill=INK2)
        rising_cards(d, mid, top - 2, colour=R[3])
        d.rectangle([1, top + 2, w - 2, top + 5], fill=P0, outline=P5)
    return im


VERSIONS = [
    (packet_a, 'A Parchment and wax seal'),
    (packet_b, 'B Wrapped deck, cord and clasp'),
    (packet_c, 'C Woodcut paper wrapper and band'),
]


def screen_with(packs_at, base):
    scr = Image.open(base).convert('RGBA')
    for (cx, bottom), p in packs_at:
        p2 = big(p)
        scr.alpha_composite(p2, (int(cx - p2.width / 2), int(bottom - p2.height)))
    return scr


def main():
    bare = f'{D}/en/01-bare_0_f1.png'
    today = f'{D}/en/01-pouch_0_f1.png'
    slots = [(110, 336), (197, 336), (284, 336)]
    W, panel_h = 360, 470
    sheet = Image.new('RGBA', (W * 4 + 40 * 5, panel_h + 90 + 380 * 3 + 20), hx('10141F'))
    shots = [Image.open(today).convert('RGBA')]
    for fn, _ in VERSIONS:
        shots.append(screen_with([(s, fn(k, 'closed', w=36)) for s, k in
                                  zip(slots, ['gear', 'supplies', 'purse'])], bare))
    for i, (s, n) in enumerate(zip(shots, ['Today'] + [n for _, n in VERSIONS])):
        x = 40 + i * (W + 40)
        sheet.alpha_composite(s.crop((0, 0, W, panel_h)), (x, 30))
        label(sheet, n, (x, 8), 15)
    y = panel_h + 90
    for fn, n in VERSIONS:
        label(sheet, f'{n}: Gear, Supplies, Purse, Gamble, a clan (large); then closed, torn, cards out', (40, y - 40), 14)
        x = 40
        for k in ['gear', 'supplies', 'purse', 'gamble']:
            p = big(fn(k, 'closed'))
            sheet.alpha_composite(p, (x, y + 320 - p.height))
            x += p.width + 14
        cp = big(fn('crows', 'closed', w=44, h=104))
        sheet.alpha_composite(cp, (x, y + 320 - cp.height))
        x += cp.width + 40
        for st in ['closed', 'torn', 'open']:
            p = big(fn('gear', st))
            sheet.alpha_composite(p, (x, y + 320 - p.height))
            label(sheet, {'open': 'cards out'}.get(st, st), (x + 18, y + 324), 12)
            x += p.width + 14
        y += 380
    sheet.save(f'{D}/medieval_board.png')
    print(sheet.size)


if __name__ == '__main__':
    main()
