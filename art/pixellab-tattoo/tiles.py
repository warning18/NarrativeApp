"""Tattoo tiles: PixelLab sak-yant motifs snapped to ink, plus the repeating band, corner, end cap and spine drawn by code (PixelLab gave noise at 16 px). Mock card back. python3 art/pixellab-tattoo/tiles.py"""
import json,os
import numpy as np
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
INK=H('151D28')+(255,);GREY=H('394A50')+(255,);CREAM=H('E7D5B3')+(255,);T=(0,0,0,0)
os.makedirs('art/pixellab-tattoo/final',exist_ok=True)
def new():return Image.new('RGBA',(16,16),T)
def band():
    im=new();p=im.load()
    for x in range(16):
        p[x,1]=INK;p[x,14]=INK
        for off,(a,b,c,d_) in ((0,(0,6,0,0)),):pass
    for per in (0,8):
        for y,(x0,x1) in zip((2,3,4,5),((0,6),(1,5),(2,4),(3,3))):
            for x in range(x0,x1+1):p[per+x,y]=INK            # teeth hanging from the top line
        for y,(x0,x1) in zip((13,12,11,10),((0,6),(1,5),(2,4),(3,3))):
            for x in range(x0,x1+1):p[per+x,y]=INK            # spearheads rising from the bottom line
        for x,y in enumerate((8,7,7,7,8,9,9,9)):p[per+x,y]=GREY   # the wave between
        p[per+7,3]=GREY;p[per+7,12]=GREY                          # a dot in each gap
    return im
def corner():
    """A mitred join: above the diagonal the top band, below it the left band (the band turned a quarter), with a small knot in the corner."""
    b=band();l=b.rotate(90,expand=True);im=new();p=im.load();pb=b.load();pl=l.load()
    for y in range(16):
        for x in range(16):
            p[x,y]=pb[x,y] if x>=y else pl[x,y]
    for x,y in((2,2),(3,2),(2,3),(3,3),(4,3),(3,4)):p[x,y]=INK
    for x,y in((1,1),):p[x,y]=INK
    return im
def cap():
    im=new();d=ImageDraw.Draw(im)
    for x in range(0,7):im.putpixel((x,1),INK);im.putpixel((x,14),INK)
    d.polygon([(7,1),(15,7),(15,8),(7,14)],outline=INK)
    d.polygon([(9,5),(12,7),(12,8),(9,10)],fill=INK)
    for y in (4,11):im.putpixel((8,y),GREY)
    return im
def spine():
    im=new();p=im.load()
    for k in range(4):
        for x,y in((8-k,4-(3-k)),(8+k,4-(3-k)),(8-k,4+(3-k)),(8+k,4+(3-k))):p[x,y]=INK
    p[8,4]=GREY;p[8,0]=GREY;p[8,8]=GREY
    for k in range(4):p[8-k,10+k]=INK;p[8+k,10+k]=INK
    return im
def yantra(k,n=0,crop=0):
    im=Image.open(f'art/pixellab-tattoo/raw/{k}_{n}/get_image_0.png').convert('RGB')
    if crop:im=im.crop((crop,crop,28-crop,28-crop))
    a=np.array(im).astype(float)
    pal=np.array([H('E7D5B3'),H('D7B594'),H('394A50'),H('151D28')],float);dd=((a[...,None,:]-pal[None,None])**2).sum(3);idx=dd.argmin(2)
    o=np.zeros(a.shape[:2]+(4,),np.uint8)
    for i,c in enumerate((None,None,GREY,INK)):
        if c:o[idx==i]=c
    # the cream and its shade, and the grey outside the frame, become transparent (the card centre shows through)
    h,w=idx.shape;seen=np.zeros((h,w),bool);q=[(y,x) for y in range(h) for x in range(w) if y in(0,h-1) or x in(0,w-1)]
    while q:
        y,x=q.pop()
        if not(0<=y<h and 0<=x<w) or seen[y,x] or idx[y,x]==3:continue
        seen[y,x]=True;o[y,x]=(0,0,0,0);q+=[(y+1,x),(y-1,x),(y,x+1),(y,x-1)]
    o[(idx<=1)]=(0,0,0,0)
    return Image.fromarray(o)
tiles={'band':band(),'corner':corner(),'cap':cap(),'spine':spine(),'yantra1':yantra('yantra1',1,3),'yantra2':yantra('yantra2')}
for k,v in tiles.items():v.save(f'art/pixellab-tattoo/final/tattoo_{k}.png')
# mock card back 120x168
W,Hh=120,168;card=Image.new('RGBA',(W,Hh),CREAM);S=lambda im,r:im.rotate(r,expand=True)
b=tiles['band'];c=tiles['corner']
for x in range(16,W-16,16):card.alpha_composite(b,(x,0));card.alpha_composite(b.transpose(Image.FLIP_TOP_BOTTOM),(x,Hh-16))
for y in range(16,Hh-16,16):card.alpha_composite(S(b,90),(0,y));card.alpha_composite(S(b,-90),(W-16,y))
card.alpha_composite(c,(0,0));card.alpha_composite(c.transpose(Image.FLIP_LEFT_RIGHT),(W-16,0));card.alpha_composite(c.transpose(Image.FLIP_TOP_BOTTOM),(0,Hh-16));card.alpha_composite(c.transpose(Image.FLIP_LEFT_RIGHT).transpose(Image.FLIP_TOP_BOTTOM),(W-16,Hh-16))
sp=tiles['spine'];y0=30
for y in range(y0,Hh//2-14-16+1,16):card.alpha_composite(sp,(W//2-8,y))
for y in range(Hh//2+14,Hh-30,16):card.alpha_composite(sp,(W//2-8,y))
card.alpha_composite(S(tiles['cap'],90),(W//2-8,y0-16));card.alpha_composite(S(tiles['cap'],-90),(W//2-8,Hh-30))
card.alpha_composite(tiles['yantra1'],(W//2-14,Hh//2-14))
B=Image.new('RGBA',(W*4+8,Hh*4+8),(60,62,76,255));B.alpha_composite(card.resize((W*4,Hh*4),Image.NEAREST),(4,4));B.convert('RGB').save('docs/art/boards/tattoo-mock-card.png')
# contact sheet
C=Image.new('RGBA',(6*150,200),(231,213,179,255));d=ImageDraw.Draw(C)
for i,(k,v) in enumerate(tiles.items()):
    s=v.resize((v.width*(8 if v.width==16 else 5),)*2,Image.NEAREST);C.alpha_composite(s,(i*150+4,22));d.text((i*150+4,4),k,fill=INK)
C.convert('RGB').save('docs/art/boards/tattoo-tiles.png')
