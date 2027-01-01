"""Boom Hammer blow built by hand from rotations of the 4-part picture (96 canvas, foot row 92): rise, slam, flash, chips, flat ink dust, ink trail. python3 blow_hand.py"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
D='art/handoff/goblin-weapons/boom_hammer_slab/'
base=Image.open(D+'hammer_part4_96.png').convert('RGBA')
INK=(31,38,51,255);INK2=(58,68,80,255);INK3=(76,88,101,255);LIGHT=(163,179,186,255);MID=(89,100,109,255);FL=(255,246,224,255);EM=(255,140,20,255);EM2=(255,190,60,255)
PIV=(77,91)  # the beam end
rng=np.random.RandomState(9)
def pose(angle,dx=0,dy=0,ground=False):
    """rotate about the beam end; if ground, shift so the lowest opaque row is 92"""
    im=base.rotate(angle,resample=Image.NEAREST,center=PIV,expand=False)
    a=np.array(im)
    ys=np.where(a[...,3]>0)[0]
    if ground: dy=92-ys.max()
    sh=Image.new('RGBA',(96,96),(0,0,0,0));sh.alpha_composite(im,(0,0))
    a=np.roll(np.roll(np.array(sh),dy,0),dx,1)
    return Image.fromarray(a)
def silhouette(im,col):
    a=np.array(im);m=a[...,3]>0;o=np.zeros_like(a)
    edge=m&~ndi.binary_erosion(m,iterations=2)       # a dry outline only: the trail of the swing
    o[edge]=col;return Image.fromarray(o)
def dust(frame,cx,radius,height,density=1.0):
    a=np.array(frame)
    for side in (-1,1):
        for k in range(int(radius*1.6*density)):
            x=cx+side*rng.randint(2,radius);y=92-rng.randint(0,max(1,int(height*(1-abs(x-cx)/(radius+1)))))
            w=rng.randint(2,5);h=rng.randint(2,4)
            col=INK2 if rng.rand()<.55 else (INK3 if rng.rand()<.5 else INK)
            if 0<=x<96-w and 0<=y-h>=-1:
                a[max(0,y-h):y,x:x+w]=col
    return Image.fromarray(a)
def chips(frame,cx,cy,spread,n):
    a=np.array(frame)
    for _ in range(n):
        ang=rng.uniform(-np.pi*0.95,-np.pi*0.05);r=rng.uniform(spread*.4,spread)
        x=int(cx+np.cos(ang)*r);y=int(cy+np.sin(ang)*r*0.8);s=rng.randint(1,3)
        col=(LIGHT,MID,INK)[rng.randint(0,3)]
        if 0<=x<94 and 0<=y<94: a[y:y+s,x:x+s]=col
    return Image.fromarray(a)
def flash(frame,cx,cy,r):
    a=np.array(frame)
    for y in range(cy-r,cy+r+1):
        for x in range(cx-r*2,cx+r*2+1):
            if 0<=x<96 and 0<=y<96:
                d=abs(x-cx)/2+abs(y-cy)
                if d<=r*0.5: a[y,x]=FL
                elif d<=r*0.8 and (x+y)%2==0: a[y,x]=EM2
                elif d<=r and (x*3+y*5)%7==0: a[y,x]=EM
    return Image.fromarray(a)
def compose(*layers):
    c=Image.new('RGBA',(96,96),(0,0,0,0))
    for l in layers: c.alpha_composite(l)
    return c
frames=[]
P0=pose(0)
frames.append(P0)
rise=[(-6,0,-6),(-14,-2,-12),(-22,-4,-18)]
top=pose(-26,-5,-22)
poses=[pose(a,dx,dy) for a,dx,dy in rise]+[top]
frames+=poses
# slam: fast fall with an ink trail made of the last two raised poses as flat ink ghosts
slam=pose(18,-4,-8);ghost1=silhouette(top,INK2);ghost2=silhouette(poses[-2],INK)
f=compose(ghost2,ghost1,slam);frames.append(f)
imp=pose(48,-8,0,ground=True)
ia=np.array(imp);ys,xs=np.where(ia[...,3]>0);cx=int(xs[np.argmax(ys)]);cy=int(ys.max())
ghostsl=silhouette(slam,INK2)
f=compose(silhouette(top,INK),ghostsl,imp);f=flash(f,cx+2,cy-3,15);f=chips(f,cx,cy-6,30,26);f=dust(f,cx,26,15);frames.append(f)   # IMPACT = icon
f=compose(imp);f=chips(f,cx,cy-10,36,16);f=dust(f,cx,34,16);frames.append(f)
f=compose(imp);f=chips(f,cx,cy-4,34,6);f=dust(f,cx,40,12);frames.append(f)
imp2=pose(38,-6,0,ground=True)
f=compose(imp2);f=dust(f,cx,44,9,.8);frames.append(f)
f=compose(pose(20,-3,0,ground=True));f=dust(f,cx,46,6,.5);frames.append(f)
f=compose(P0);f=dust(f,cx,46,4,.3);frames.append(f)
frames.append(P0)
out='art/pixellab-goblin/raw/blow_hand/';import os;os.makedirs(out,exist_ok=True)
for i,fr in enumerate(frames): fr.save(out+f'f{i:02d}.png')
sheet=Image.new('RGBA',(len(frames)*100,100),(26,28,36,255))
for k,fr in enumerate(frames): sheet.alpha_composite(fr,(k*100+2,2))
sheet.save('/tmp/trs/blow_sheet.png');print(len(frames),'impact index 7')
