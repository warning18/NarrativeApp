"""Seven parts for crossbow, bomb, machine, pump: 1 a bare iron part, 2 half-size stone, 3 three quarters, 4 the weapon unchanged, 5-7 one more whole stone each (cut from the same drawing). 96x96, foot row 92, centre col 48."""
import sys,os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/stills4/'
MID=(89,100,109,255)
def ld(n): return np.array(Image.open(D+f'{n}_cut_64.png').convert('RGBA'))
def rng_mask(shape,boxes):
    m=np.zeros(shape,bool)
    for (x0,x1,y0,y1) in boxes: m[y0:y1,x0:x1]=True
    return m
IRON={ 'crossbow':[(50,64,8,48),(3,50,43,54)],          # bow arms + nut
       'bomb':[(24,58,0,13),(50,64,36,44)],             # fuse pipe + carry bar
       'machine':[(34,60,0,16),(4,62,45,52)],           # chimney + sledge beams
       'pump':[(0,64,0,18),(38,64,44,64)] }             # lever + nozzle and drip
def to96(a,ox,oy):
    c=np.zeros((96,96,4),np.uint8)
    for y in range(64):
        for x in range(64):
            if a[y,x,3] and 0<=y+oy<96 and 0<=x+ox<96: c[y+oy,x+ox]=a[y,x]
    return c
def rot96(a96,angle,center,dx=0,dy=0):
    S=4;im=Image.fromarray(a96).resize((96*S,96*S),Image.NEAREST)
    r=im.rotate(angle,resample=Image.NEAREST,center=(center[0]*S,center[1]*S))
    a=np.array(resample(r,96,96));a[...,3]=np.where(a[...,3]>127,255,0)
    return np.roll(np.roll(a,dy,0),dx,1)
def over(b,t):
    o=b.copy();m=t[...,3]>0;o[m]=t[m];return o
def fit_inside(a,margin=2):
    ys,xs=np.where(a[...,3]>0)
    dx=max(0,margin-xs.min())-max(0,xs.max()-(95-margin));dy=max(0,margin-ys.min())-max(0,ys.max()-(95-margin))
    return np.roll(np.roll(a,dy,0),dx,1)
def piece(stone,fx,fy,seed):
    ys,xs=np.where(stone[...,3]>0);cx,cy=xs.mean(),ys.mean();w=xs.max()-xs.min()+1;h=ys.max()-ys.min()+1
    rr=np.random.RandomState(seed);sel=np.zeros((64,64),bool);step=5
    for by in range(0,64,step):
        for bx in range(0,64,step):
            if abs(bx+step/2-cx)<=w*fx/2+rr.uniform(-1.2,1.2)*step and abs(by+step/2-cy)<=h*fy/2+rr.uniform(-1.2,1.2)*step: sel[by:by+step,bx:bx+step]=True
    sel&=(stone[...,3]>0)
    lab,nl=ndi.label(sel)
    if nl>1: sel&=(lab==(int(np.argmax(ndi.sum(sel,lab,range(1,nl+1))))+1))
    a=np.zeros((64,64,4),np.uint8);a[sel]=stone[sel]
    e=sel&~ndi.binary_erosion(sel,border_value=0);a[e]=(0,0,0,255)
    return a
def unglow(a):
    """no ember, no green before part 4: orange and green cracks go back to stone"""
    b=a.copy();r,g,bl=b[...,0].astype(int),b[...,1].astype(int),b[...,2].astype(int)
    m=(b[...,3]>0)&(((r>g+40)&(r>170))|((g>r+40)&(g>120)&(bl<120)))
    b[m]=MID;return b
EXTRA={'crossbow':[(12,14,-12),(-10,-16,-10),(22,-10,4)],
       'bomb':[(8,8,-8),(-10,-8,-6),(14,-6,0)],
       'machine':[(8,0,-16),(-8,-2,-28),(12,-14,-10)],
       'pump':[(8,-12,-2),(-8,12,-6),(10,-4,-14)]}
allp={}
for wname in ('crossbow','bomb','machine','pump'):
    A=ld(wname);ys,xs=np.where(A[...,3]>0)
    ox=48-(xs.min()+xs.max())//2;oy=93-(ys.max()+1)
    iron=rng_mask((64,64),IRON[wname])&(A[...,3]>0)
    ironA=np.zeros_like(A);ironA[iron]=A[iron]
    stoneA=np.zeros_like(A);stoneA[(A[...,3]>0)&~iron]=A[(A[...,3]>0)&~iron]
    plain=unglow(stoneA)
    parts={}
    iron1=ironA.copy()
    if wname=='bomb': iron1[30:,:]=0
    parts[1]=fit_inside(to96(iron1,ox,oy))
    parts[2]=to96(ironA,ox,oy)
    parts[2]=over(parts[2],to96(piece(plain,0.5,0.5,3),ox,oy))
    parts[3]=over(to96(ironA,ox,oy),to96(piece(plain,0.76,0.76,5),ox,oy))
    parts[4]=to96(A,ox,oy)
    base=to96(A,ox,oy);stone96=to96(stoneA,ox,oy)
    centre=(ox+int(xs.mean()),oy+int(ys.mean()))
    cur=base
    for k,(ang,dx,dy) in enumerate(EXTRA[wname]):
        cp=rot96(stone96,ang,centre,dx=dx,dy=dy)
        cp=fit_inside(cp,3)
        cur=over(cp,cur)          # the extra whole stone sits BEHIND the weapon
        parts[5+k]=cur.copy()
    for k_ in list(parts):
        a_=parts[k_];lab,nl=ndi.label(a_[...,3]>0,structure=np.ones((3,3)));sz=ndi.sum(a_[...,3]>0,lab,range(1,nl+1))
        for l_ in range(1,nl+1):
            if sz[l_-1]<18: a_[lab==l_]=0
        parts[k_]=fit_inside(a_,2) if k_>=5 else a_
    allp[wname]=parts
    Dw=D+f'{wname}_parts7/';os.makedirs(Dw,exist_ok=True)
    for i in range(1,8):
        a=allp[wname][i];Image.fromarray(a).save(Dw+f'{wname}_part_{i}.png')
        b=Image.fromarray(a).getbbox();print(wname,i,b,'px',int((a[...,3]>0).sum()))
bg=(46,54,68,255)
sheet=Image.new('RGBA',(7*196,4*196),bg)
for r,wname in enumerate(('crossbow','bomb','machine','pump')):
    for i in range(1,8): sheet.alpha_composite(Image.fromarray(allp[wname][i]).resize((192,192),Image.NEAREST),((i-1)*196+2,r*196+2))
sheet.save(D+'four_weapons_parts_sheet.png')
