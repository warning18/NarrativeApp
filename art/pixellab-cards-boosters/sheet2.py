"""Boards v2: packets (A warm, B with 4 materials, the 'better' pair, real size) and frames v2."""
from PIL import Image,ImageDraw,ImageFont
P='art/pixellab-cards-boosters/'
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',16)
BG=(30,38,52)
def load(p): return Image.open(P+p).convert('RGBA')
def packets():
    RH=350; W=Image.new('RGB',(12*104+16,4*RH+180),BG); d=ImageDraw.Draw(W)
    def row(y,title,items):
        d.text((8,y+4),title,font=F,fill=(231,213,179)); x=8
        for p in items:
            im=load(p); big=im.resize((im.width*2,im.height*2),Image.NEAREST); W.paste(big,(x,y+28+(320-big.height)),big); x+=104
    row(0,'A: a richer sealed letter, warm tints per kind (gear, supplies, clan crows)',[f'packets/A/packet_A_{k}_{s}.png' for k in ('gear','supplies','crows') for s in ('closed','cracked','open')])
    row(RH,'B: a medieval pack, four materials (leather, linen, velvet, charcoal clan cloth), a light stamped emblem, the tear follows the crimp',
        [f'packets/B2/packet_B_{k}_{s}.png' for k in ('gear','supplies','purse') for s in ('closed','cracked','open')]+[f'packets/B3/packet_B_clan_{k}_{s}.png' for k in ('crows','mire') for s in ('closed','cracked','open')][:6] if False else [f'packets/B2/packet_B_{k}_{s}.png' for k in ('gear','supplies','purse') for s in ('closed','cracked','open')]+[f'packets/B3/packet_B_clan_{k}_{s}.png' for k in ('crows',) for s in ('closed','cracked','open')])
    row(2*RH,'"better packet", gear: A gold ribbon + gilded seal | B double gold cord, gold seal, brass corners | last: B open pack, hand-painted',
        [f'packets/better/packet_{d_}_gear_better_{s}.png' for d_ in 'AB' for s in ('closed','open')]+['packets/B2/packet_B_gear_open_painted.png'])
    row(3*RH,'B clans: each clan its own cloth tone, one plain fold, a light emblem: crows, mire (dominion, vigil, compact, penitents are in the folder)',[f'packets/B3/packet_B_clan_{k}_{s}.png' for k in ('crows','mire') for s in ('closed','cracked','open')])
    y=4*RH+10; d.text((8,y),'closed at 1 art px = 1 px (the page shows them 56-64 dp wide): A gear, supplies, crows | B gear, supplies, purse, crows',font=F,fill=(231,213,179)); x=8
    for p in [f'packets/A/packet_A_{k}_closed.png' for k in ('gear','supplies','crows')]+[f'packets/B2/packet_B_{k}_closed.png' for k in ('gear','supplies','purse')]+[f'packets/B3/packet_B_clan_{k}_closed.png' for k in ('crows','mire')]:
        im=load(p); W.paste(im,(x,y+26),im); x+=62
    W.save('docs/art/boards/cards-boosters-packets.png'); print(W.size)
def cardmock(frame,icon):
    fr=load(frame); c=Image.new('RGBA',(104,172),(21,29,40,255)); d=ImageDraw.Draw(c)
    # warm parchment ground inside the frame (today's cards keep their warm grounds)
    d.rectangle((9,9,94,162),fill=(60,40,40,255))
    d.rectangle((11,11,92,108),fill=(231,213,179,255))
    for y in range(11,108,2):
        if (y//2)%3==0: d.line([(11,y),(92,y)],fill=(215,181,148,255))
    ic=Image.open('/tmp/sk/assets/icons/skills/'+icon+'.png').convert('RGBA'); c.alpha_composite(ic.resize((64,64),Image.NEAREST),(20,28))
    d.rectangle((11,110,92,124),fill=(9,10,20,255)); d.line([(30,117),(74,117)],fill=(231,213,179,255),width=2)
    d.rectangle((11,126,92,160),fill=(215,181,148,255))
    for y in (136,146): d.line([(20,y),(84,y)],fill=(122,72,65,255))
    c.alpha_composite(fr); return c
def frames():
    RH=380; W=Image.new('RGB',(3*(208+130)+16,2*RH+30),(40,34,38)); d=ImageDraw.Draw(W)
    icons={'common':'basic_strike','rare':'fireball','legendary':'wrath_of_dawn'}
    for r,dirn in enumerate('AB'):
        d.text((8,r*RH+4),{'A':'A: one family, warm metals: dark iron | bronze, corner bosses and a medallion | gold, a crest and crown corners','B':'B: iron and leather: plain | bronze, corner plates and studs | gold, 20 studs, a five-tooth crown (one broken)'}[dirn],font=F,fill=(231,213,179))
        x=8
        for rar in ('common','rare','legendary'):
            fp=f'frames2/frame_{dirn}_{rar}.png'; cm=cardmock(fp,icons[rar]); W.paste(cm.resize((208,344),Image.NEAREST),(x,r*RH+28))
            sm=Image.new('RGBA',(104,172),(60,48,52,255)); sm.alpha_composite(load(fp)); W.paste(sm.convert('RGB'),(x+216,r*RH+28)); W.paste(cm.convert('RGB'),(x+216,r*RH+28)) if False else None
            x+=338
    W.save('docs/art/boards/cards-boosters-frames.png'); print(W.size)
if __name__=='__main__': packets(); frames()
