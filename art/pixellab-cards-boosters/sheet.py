"""The two boards: packets (A and B, gear / supplies / crows, closed cracked open, x2 and x1) and card frames (A and B, common rare legendary, on a mock card, x2 and x1)."""
from PIL import Image,ImageDraw,ImageFont
P='art/pixellab-cards-boosters/'
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',16)
BG=(30,38,52)
def packets():
    RH=360
    W=Image.new('RGB',(9*104+16,2*RH+130),BG); d=ImageDraw.Draw(W)
    for r,dirn in enumerate('AB'):
        d.text((8,r*RH+4),{'A':'A: a richer sealed letter (paper tint, ribbon and seal per kind, a bigger seal)','B':'B: a medieval cloth / leather pack, crimped top bound with twine, a big stamped emblem'}[dirn],font=F,fill=(231,213,179))
        x=8
        for kind in ('gear','supplies','crows'):
            for st in ('closed','cracked','open'):
                im=Image.open(P+f'packets/{dirn}/packet_{dirn}_{kind}_{st}.png').convert('RGBA'); big=im.resize((im.width*2,im.height*2),Image.NEAREST)
                W.paste(big,(x,r*RH+28+(330-big.height)),big); x+=104
    d.text((8,2*RH+6),'closed, 1 art px = 1 px (the page shows them about 56-64 dp wide): A left, B right',font=F,fill=(231,213,179))
    x=8
    for dirn in 'AB':
        for kind in ('gear','supplies','crows'):
            im=Image.open(P+f'packets/{dirn}/packet_{dirn}_{kind}_closed.png').convert('RGBA'); W.paste(im,(x,2*RH+30),im); x+=62
        x+=40
    W.save('docs/art/boards/cards-boosters-packets.png'); print(W.size)
def cardmock(frame,icon,name):
    fr=Image.open(frame).convert('RGBA'); c=Image.new('RGBA',(104,172),(21,29,40,255)); d=ImageDraw.Draw(c)
    for y in range(11,108):
        k=int(26*(y-11)/97); d.line([(11,y),(92,y)],fill=(28+k//2,38+k//2,54+k//2,255))
    ic=Image.open('/tmp/sk/assets/icons/skills/'+icon+'.png').convert('RGBA'); c.alpha_composite(ic.resize((64,64),Image.NEAREST),(20,28))
    d.rectangle((11,110,92,124),fill=(9,10,20,255)); d.line([(30,117),(74,117)],fill=(199,207,204,255),width=2)
    for y in (133,142): d.line([(20,y),(84,y)],fill=(87,114,119,255))
    c.alpha_composite(fr); return c
def frames():
    RH=380
    W=Image.new('RGB',(3*(208+130)+16,2*RH+30),BG); d=ImageDraw.Draw(W)
    icons={'common':('basic_strike',),'rare':('fireball',),'legendary':('wrath_of_dawn',)}
    for r,dirn in enumerate('AB'):
        d.text((8,r*RH+4),{'A':'A: one family, refined (a bevelled band, a larger window, rarity in the silhouette: ticks, corner brackets and a gem, crowns)','B':'B: bolder iron + leather: studs that count up (0, 8, 20), a broken crown edge for legendary'}[dirn],font=F,fill=(231,213,179))
        x=8
        for rar in ('common','rare','legendary'):
            cm=cardmock(P+f'frames/frame_{dirn}_{rar}.png',icons[rar][0],rar); big=cm.resize((208,344),Image.NEAREST); W.paste(big,(x,r*RH+28))
            fr=Image.open(P+f'frames/frame_{dirn}_{rar}.png').convert('RGBA'); bg=Image.new('RGBA',(104,172),(52,60,76,255)); bg.alpha_composite(fr)
            W.paste(bg.convert('RGB'),(x+216,r*RH+28)); W.paste(cm.convert('RGB'),(x+216,r*RH+28+180)) if False else None
            x+=208+130
    W.save('docs/art/boards/cards-boosters-frames.png'); print(W.size)
if __name__=='__main__': packets(); frames()
