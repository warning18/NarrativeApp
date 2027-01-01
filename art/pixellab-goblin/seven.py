"""Boom Hammer in 7 parts on the 96x96 canvas (same scale, 64-space offset (18,33), foot row 92). 1 beam, 2 slab head, 3 broken corner, 4 ember + tube (complete), 5 second tube, 6 crooked drum, 7 rocket wedge + smoke."""
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
OFF=(18,33)
BLK=(0,0,0,255);LIGHT=(163,179,186,255);MID=(89,100,109,255);DARK=(42,45,52,255);INK=(9,10,20,255);EDGE=(89,100,109,255)
RL=(192,114,59,255);RM=(150,71,19,255);RD=(114,44,8,255);EMB=(255,140,20,255);EMB2=(255,190,60,255)
def canvas_of(i,short=False):
    c=Image.new('RGBA',(96,96),(0,0,0,0))
    im=Image.open(f'art/pixellab-goblin/raw/parts/p{i}.png').convert('RGBA')
    if short:
        a=np.array(im)
        for y in range(64):
            for x in range(64):
                if x>=45 and y>=44 and abs((x-y)+1)<=5 and a[y,x,3]: a[y,x]=0
        # square the cut end with a black edge
        for t in range(-4,5):
            x=45+t//2;yy=44+ (t//2)+0
        im=Image.fromarray(a)
    c.alpha_composite(im,OFF);return c
def P(x,y): return (x+OFF[0],y+OFF[1])
def poly(d,pts,fill,outline=BLK): d.polygon([P(*p) for p in pts],fill=fill,outline=outline)
def tube(d,a,b,th=3):
    (x0,y0),(x1,y1)=a,b;n=max(abs(x1-x0),abs(y1-y0))+1
    for i in range(n):
        x=round(x0+(x1-x0)*i/(n-1));y=round(y0+(y1-y0)*i/(n-1))
        for j,cc in enumerate((BLK,RL,RM,RD,BLK)[:th+2]): d.point(P(x,y+j-1),fill=cc)
    for j in range(th+2): d.point(P(x1,y1+j-1),fill=BLK)
def extras(c,level):
    d=ImageDraw.Draw(c)
    if level>=5:   # second tube, back and up
        tube(d,(30,9),(50,-9),3)
    if level>=6:   # crooked drum strapped on the top left
        import math
        cx,cy=62,47;w,h=30,17;ang=math.radians(-18)
        def rot(x,y): return (cx+x*math.cos(ang)-y*math.sin(ang),cy+x*math.sin(ang)+y*math.cos(ang))
        body=[rot(-w/2,-h/2),rot(w/2,-h/2),rot(w/2,h/2),rot(-w/2,h/2)]
        poly(d,body,DARK)
        top=[rot(-w/2+1,-h/2+1),rot(w/2-1,-h/2+1),rot(w/2-1,-h/2+4),rot(-w/2+1,-h/2+4)]
        poly(d,top,MID,outline=None)
        for sx in (-6,5):   # straps
            s=[rot(sx,-h/2),rot(sx+2,-h/2),rot(sx+2,h/2),rot(sx,h/2)]
            poly(d,s,BLK)
        v=[rot(8,-h/2-3),rot(11,-h/2-3),rot(11,-h/2),rot(8,-h/2)];poly(d,v,RM)   # valve stub
    if level>=7:   # rocket wedge jammed in the front, pointing left-down, with smoke
        poly(d,[(10,36),(-10,30),(-22,34),(-10,42),(8,43)],DARK)
        poly(d,[(10,36),(-10,30),(-22,34),(-8,35)],MID,outline=None)
        d.line([P(-22,34),P(-10,30)],fill=BLK);d.line([P(-22,34),P(-10,42)],fill=BLK)
        for (x,y) in ((-23,34),(-24,34),(-23,35),(-24,33)): d.point(P(x,y),fill=EMB2)
        for (x,y) in ((-21,34),(-22,35),(-22,33)): d.point(P(x,y),fill=EMB)
        # smoke: flat ink masses with a mid-grey edge, rising
        for (cx,cy,r) in ((-20,24,5),(-16,14,6),(-8,5,7)):
            m=Image.new('L',(96,96),0);ImageDraw.Draw(m).ellipse([P(cx-r,cy-r),P(cx+r,cy+r)],fill=255)
            mk=np.array(m)>0;e=mk&~ndi.binary_erosion(mk,iterations=1)
            a=np.array(c);a[mk]=INK;a[e]=EDGE;c.paste(Image.fromarray(a))
            d=ImageDraw.Draw(c)
    return c
out=[]
for i in range(1,8):
    c=canvas_of(min(i,4),short=(i<=3));c=extras(c,i)
    # keep inside the canvas and check feet
    c.save(f'art/pixellab-goblin/raw/parts/seven_{i}.png');out.append(c)
for i,c in enumerate(out,1):
    b=c.getbbox();print(i,b,'w',b[2]-b[0],'bottom row',b[3]-1)
sh=Image.new('RGBA',(7*196,196),(46,54,68,255))
for k,c in enumerate(out): sh.alpha_composite(c.resize((192,192),Image.NEAREST),(k*196+2,2))
sh.save('/tmp/trs/seven.png')
