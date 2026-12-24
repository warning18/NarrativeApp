"""Improved basic-blow strips by code (0 gens): slash (a sweeping crescent), pierce (a thrust streak with a tip flash), impact (a starburst).
Each 8 frames of 64x64, the target's centre at (32,32). python3 blows.py"""
import math,random
from PIL import Image
def hx(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
CREAM=hx('FFF6E0');WHITE=hx('E7EBE9');S2=hx('A8B5B2');S3=hx('819796');S4=hx('577277');GOLD=hx('F2C14E');ORG=hx('DE9E41');RED=hx('CF573C');INK=hx('090A14')
def pp(px,x,y,c,W=64,H=64):
    x=int(round(x));y=int(round(y))
    if 0<=x<W and 0<=y<H:px[x,y]=c
def slash(t):
    im=Image.new('RGBA',(64,64),(0,0,0,0));px=im.load()
    cx,cy=34,38;R=25
    a_start=-150;a_end=-10                       # sweeps from the upper left across to the right (degrees, 0 = right, up negative)
    prog=min(1,(t+1)/6)                          # the blade's head goes round over frames 0-5
    head=a_start+(a_end-a_start)*prog
    fade=0 if t<6 else (t-5)/3.0
    N=90
    for k in range(N+1):
        s=k/N                                     # 0 = tail, 1 = head
        a=math.radians(a_start+(head-a_start)*s)
        th=int(round(1.5+5.2*s))                   # thin tail, thick head (up to 4 px)
        for j in range(th):
            r=R-j+ (1 if th>2 else 0)
            x=cx+math.cos(a)*r*1.05;y=cy+math.sin(a)*r*0.95
            c=CREAM if (s>0.6 and j<=th//2) else (WHITE if s>0.35 else (S2 if s>0.15 else S3))
            if fade>0 and random.Random(k*7+t).random()<fade:continue
            pp(px,x,y,c)
        if s>0.85 and fade<0.6:                   # the dark outline under the bright head
            pass
    if t<6:                                       # sparks flying from the head
        a=math.radians(head);rnd=random.Random(t)
        for i in range(5):
            d=R+2+rnd.random()*7;aa=a+rnd.uniform(-.35,.35)
            pp(px,cx+math.cos(aa)*d,cy+math.sin(aa)*d,GOLD if i%2 else CREAM)
    if t in (5,6,7):                              # the cut left behind on the target: a short bright line
        a=math.radians(a_end)
        L=14-t*1.5
        for k in range(int(L)):
            pp(px,cx+8+k,cy-10+k*0.9,CREAM if t==5 else S2)
    return im
def pierce(t):
    im=Image.new('RGBA',(64,64),(0,0,0,0));px=im.load()
    cx,cy=34,32
    ln=[10,26,34,34,30,24,16,8][t]                # the streak's length from the left; fades from its tail
    tail=0 if t<4 else (t-3)*9
    for x in range(int(cx-ln),int(cx-ln+ln)):
        if x<cx-tail:
            s=(x-(cx-ln))/max(1,ln)
            w=2+int(round(4*s))                   # thin behind, 3 px at the tip
            for j in range(-(w//2),w//2+1):
                pp(px,x,cy+j+ (x-cx)*0.0,CREAM if s>0.5 else (WHITE if s>0.25 else S2))
    if 1<=t<=5:                                   # the tip flash and a burst of sparks at the target
        r=[0,9,11,8,6,4][t]
        for a in range(8):
            ang=a*math.pi/4;l=r*(1.0 if a%2==0 else 0.6)
            for k in range(int(l)+1):pp(px,cx+math.cos(ang)*k,cy+math.sin(ang)*k,CREAM if k<l*0.6 else GOLD)
        for dx in range(-3,4):
            for dy in range(-3,4):
                if dx*dx+dy*dy<=9:pp(px,cx+dx,cy+dy,CREAM)
    if t>=2:
        rnd=random.Random(t)
        for i in range(6):
            d=4+(t-1)*3+rnd.random()*3;a=rnd.uniform(-1.2,1.2)
            pp(px,cx+math.cos(a)*d,cy+math.sin(a)*d,GOLD if i%2 else S2)
    return im
def impact(t):
    im=Image.new('RGBA',(64,64),(0,0,0,0));px=im.load()
    cx,cy=32,32;rnd=random.Random(2)
    if t<=4:
        r=[9,17,22,19,14][t]
        for a in range(12):                         # 12 spikes, long and short
            ang=a*math.pi/6+0.1;l=r*(1.0 if a%2==0 else 0.55)
            for k in range(int(l)+1):
                w=4 if k<l*0.3 else (3 if k<l*0.55 else 2)
                c=CREAM if k<l*0.45 else (GOLD if k<l*0.8 else ORG)
                for j in range(w):pp(px,cx+math.cos(ang)*k+math.sin(ang)*j*0,cy+math.sin(ang)*k+j,c)
        for y in range(-4,5):
            for x in range(-4,5):
                if x*x+y*y<=[16,26,20,12,6][t]:pp(px,cx+x,cy+y,CREAM)
    if t>=1:                                        # sparks and flecks flying out and falling
        for i in range(12):
            a=rnd.random()*2*math.pi;d=8+t*3.2*(0.6+rnd.random())
            x=cx+math.cos(a)*d;y=cy+math.sin(a)*d+t*t*0.25
            if d<28:pp(px,x,y,GOLD if i%3 else CREAM);pp(px,x+1,y,ORG) if t<5 else None
    if t>=3:                                        # a faint ring where the blow rang
        r=8+t*3.0
        for k in range(40):
            if (k+t)%3==0:
                a=k/40*2*math.pi;pp(px,cx+math.cos(a)*r,cy+math.sin(a)*r,S3 if t<6 else S4)
    return im
def outline(im):
    import numpy as np
    from scipy import ndimage as ndi
    a=np.array(im);m=a[...,3]>0;o=ndi.binary_dilation(m,structure=np.ones((3,3)))&~m
    a[o]=(9,10,20,255);return Image.fromarray(a)
if __name__=='__main__':
    out={}
    for name,fn in (('slash',slash),('pierce',pierce),('impact',impact)):
        S=Image.new('RGBA',(64*8,64),(0,0,0,0))
        for t in range(8):S.alpha_composite(outline(fn(t)),(64*t,0))
        S.save(f'art/handoff/skill-effects/fx_{name}_v2_8f.png');out[name]=S
    bg=Image.new('RGBA',(64*8,64*3+8),(32,46,55,255))
    for i,(n,S) in enumerate(out.items()):bg.alpha_composite(S,(0,i*68))
    bg.resize((bg.width*2,bg.height*2),Image.NEAREST).convert('RGB').save('/tmp/blows.png')
