"""Small weather signs (16x16, Apollo, ink outline, light top-left) by code, 0 gens."""
import numpy as np
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); W=H('EBEDE9'); w=H('C7CFCC'); g=H('A8B5B2'); G=H('819796'); s_=H('577277'); d=H('394A50'); n=H('202E37')
B1=H('4F8FBA'); B2=H('73BED3'); B3=H('A4DDDB'); Y1=H('F2C14E'); Y2=H('E8C170'); Y3=H('DE9E41'); O1=H('BE772B'); O2=H('884B2B'); A1=H('AD7757'); A2=H('C09473'); A3=H('D7B594'); E1=H('CF573C'); E2=H('DA863E')
def blank(): return np.zeros((16,16,4),np.uint8)
def disc(a,cx,cy,r,c):
    for y in range(16):
        for x in range(16):
            if (x-cx)**2+(y-cy)**2<=r*r: a[y,x]=c
def cloud(a,top,mid,bot,dy=0,dark=False):
    m=np.zeros((16,16),bool)
    for (cx,cy,r) in [(5,7+dy,3.2),(9,5.5+dy,3.8),(12,8+dy,2.8)]:
        for y in range(16):
            for x in range(16):
                if (x-cx)**2+(y-cy)**2<=r*r: m[y,x]=True
    m[8+dy:11+dy,3:14]=True
    for y in range(16):
        for x in range(16):
            if m[y,x]:
                up=y==0 or not m[y-1,x]; left=x==0 or not m[y,x-1]
                low=y>=(9+dy)
                a[y,x]=top if (up or (left and y<8+dy)) else (bot if low else mid)
    return m
def outline(a):
    o=a.copy(); al=a[...,3]>0
    for y in range(16):
        for x in range(16):
            if not al[y,x]:
                for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                    xx,yy=x+dx,y+dy
                    if 0<=xx<16 and 0<=yy<16 and al[yy,xx]: o[y,x]=INK; break
    return o
def px(a,pts,c):
    for x,y in pts: 
        if 0<=x<16 and 0<=y<16: a[y,x]=c
def sign(kind):
    a=blank()
    if kind=='clear':
        disc(a,8,8,4,Y2); disc(a,7,7,2,Y1)
        px(a,[(8,2),(8,3),(8,13),(8,12),(2,8),(3,8),(13,8),(12,8),(4,4),(11,4),(4,11),(11,11)],Y3)
    elif kind=='cloud':
        cloud(a,W,w,g,dy=1)
    elif kind=='rain':
        cloud(a,g,G,s_,dy=-2); px(a,[(4,10),(4,11),(7,11),(7,12),(10,10),(10,11),(13,11),(13,12),(5,13),(5,14),(9,13),(9,14),(12,13),(12,14)],B2); px(a,[(4,10),(7,11),(10,10),(13,11)],B3)
    elif kind=='storm':
        cloud(a,G,s_,d,dy=-3)
        px(a,[(9,9),(8,10),(7,11),(8,11),(9,11),(8,12),(7,13),(6,14)],Y1); px(a,[(9,9),(8,10)],W)
    elif kind=='snow':
        cloud(a,W,w,g,dy=-2)
        for (x,y) in [(4,11),(8,12),(12,11),(6,14),(10,14)]: px(a,[(x,y),(x-1,y),(x+1,y),(x,y-1),(x,y+1)],W) if False else px(a,[(x,y)],W)
        px(a,[(4,12),(8,13),(12,12),(6,15),(10,15)],B3); px(a,[(3,11),(5,11),(7,12),(9,12),(11,11),(13,11)],B3)
    elif kind=='fog':
        for i,(y,x0,x1,c) in enumerate([(3,3,12,g),(6,1,14,w),(9,3,15,g),(12,2,12,w)]):
            a[y:y+2,x0:x1]=c; a[y,x0:x1]=W if c is w else w
    elif kind=='dust':
        cloud(a,A3,A2,A1,dy=-1)
        px(a,[(3,12),(6,13),(9,12),(12,13),(5,14),(11,14),(8,14)],A3); px(a,[(4,12),(10,12),(7,13)],O1)
    elif kind=='ash':
        cloud(a,G,s_,d,dy=-1)
        px(a,[(4,12),(8,13),(12,12),(6,14),(10,14)],g); px(a,[(5,11),(11,11),(9,15)],E1); px(a,[(7,12)],E2)
    return outline(a)
KINDS=['clear','cloud','fog','rain','snow','dust','ash','storm']
if __name__=='__main__':
    for k in KINDS: Image.fromarray(sign(k)).save(f'art/handoff/weather-signs/weather_{k}_16.png')
    S=Image.new('RGBA',(len(KINDS)*70,150),(30,40,52,255))
    for i,k in enumerate(KINDS):
        im=Image.fromarray(sign(k)); S.alpha_composite(im.resize((64,64),Image.NEAREST),(i*70+3,4)); S.alpha_composite(im.resize((32,32),Image.NEAREST),(i*70+3,74)); S.alpha_composite(im,(i*70+40,86))
        S.alpha_composite(im.crop((0,0,16,16)).resize((24,24),Image.NEAREST),(i*70+3,112)) if False else None
    S.convert('RGB').save('docs/art/boards/weather-signs-16.png')
