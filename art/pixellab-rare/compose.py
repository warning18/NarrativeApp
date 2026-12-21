"""Compose each rare merchant: keeper + pole + banner (64x84), concept board. python3 art/pixellab-rare/compose.py"""
import numpy as np
from PIL import Image,ImageDraw,ImageFont
R='art/pixellab-rare/raw/'
KEEP={'die':R+'keeper_die_0.png','pawn':R+'keeper_pawn_0.png','scribe':R+'keeper_scribe_2.png'}
BAN={'die':R+'banner_die_split.png','pawn':R+'banner_pawn_0.png','scribe':R+'banner_scribe_0.png'}
W,H=64,84
load=lambda p:Image.open(p).convert('RGBA')
def cloth_of(p):
    ban=load(p);ban=ban.crop(ban.getbbox());c=ban.crop((0,int(ban.height*0.16),ban.width,ban.height)).resize((28,44),Image.BOX)
    a=np.array(c);a[...,3]=np.where(a[...,3]>=110,255,0);return Image.fromarray(a)
def compose(k,kimg=None,dy=0,cloth=None):
    kimg=kimg if kimg is not None else load(KEEP[k]);kc=kimg.crop(kimg.getbbox())
    C=Image.new('RGBA',(W,H),(0,0,0,0));kx=2;ky=H-1-kc.height+dy
    C.alpha_composite(kc,(kx,ky));d=ImageDraw.Draw(C);px=min(kx+kc.width-2,W-18)
    wood=(54,38,28,255);wood2=(88,64,44,255);iron=(40,44,52,255);top=8+dy
    d.rectangle((px,top,px+1,H-4+dy),fill=wood);d.line((px+1,top,px+1,H-4+dy),fill=wood2)
    d.rectangle((px-14,top-2,px+16,top-1),fill=iron);d.rectangle((px-15,top-3,px-15,top),fill=wood2);d.rectangle((px+17,top-3,px+17,top),fill=wood2);d.rectangle((px-1,top-5,px+2,top-3),fill=wood2)
    C.alpha_composite(cloth if cloth is not None else cloth_of(BAN[k]),(px-13,top))
    hy=ky+int(kc.height*0.62)
    for yy in (hy,hy+1,hy+2):
        for xx in (px-1,px,px+1,px+2):C.putpixel((xx,yy),(24,22,30,255))
    return C
if __name__=='__main__':
    f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',11)
    B=Image.new('RGB',(4*230,290),(40,50,60));d=ImageDraw.Draw(B)
    allc=[('the Stranger (scale)',load('art/handoff/merchant-new/concept_keeper_with_banner_64x84.png'))]
    for k,l in (('die','the Die-Filer (dice, amber)'),('pawn','the Pawnbroker (relics, violet)'),('scribe','the Scribe in the Margin (skills, vermilion)')):
        c=compose(k);c.save(f'art/handoff/merchant-rare/concept_{k}_64x84.png');allc.append((l,c))
    for i,(l,c) in enumerate(allc):
        big=c.resize((W*3,H*3),Image.NEAREST);B.paste(big,(i*230+10,26),big);d.text((i*230+10,6),l,font=f,fill='white')
    B.save('docs/art/boards/rare-merchants-concept.png')
