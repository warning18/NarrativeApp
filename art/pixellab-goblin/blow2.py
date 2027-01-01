"""Boom Hammer blow, second pass by hand. Canvas 160x128, impact at (80,108), same pixel scale as the 96 canvas of the weapon. python3 blow2.py"""
import sys,os
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/boom_hammer_slab/'
base0=Image.open(D+'hammer_part4_96.png').convert('RGBA')
BA=np.array(base0)
PAD=48
base=Image.new('RGBA',(192,192),(0,0,0,0));base.alpha_composite(base0,(PAD,PAD))
W,H=160,128;G=108;PIV=(77+48,91+48)
BLK=(0,0,0,255);INK=(31,38,51,255);INK2=(58,68,80,255);EDGE=(89,100,109,255);LIGHT=(163,179,186,255);MID=(89,100,109,255);FL=(255,246,224,255);EM=(255,140,20,255);EM2=(255,190,60,255);RUST=(114,44,8,255);DG=(42,45,52,255)
rng=np.random.RandomState(21)
# --- ember pixels of the base (orange) so they can be redrawn after a rotation
emb=[(x+PAD,y+PAD) for y in range(96) for x in range(96) if BA[y,x,3] and BA[y,x,0]>BA[y,x,2]+60 and BA[y,x,1]<200 and 30<y<96 and x<50]
def rot(angle):
    """supersampled rotation about the beam end, majority resampled: clean edges. returns 96x96 RGBA array and rotated ember points"""
    S=4;big=base.resize((192*S,192*S),Image.NEAREST)
    r=big.rotate(angle,resample=Image.NEAREST,center=(PIV[0]*S+S//2,PIV[1]*S+S//2))
    im=resample(r,192,192)
    a=np.array(im)
    a[...,3]=np.where(a[...,3]>127,255,0)
    th=np.deg2rad(angle);c,s=np.cos(th),np.sin(th)
    pts=[]
    for (x,y) in emb:
        dx,dy=x+.5-PIV[0]-.5,y+.5-PIV[1]-.5
        # PIL rotates counter-clockwise on screen: (dx,dy) -> (dx*c+dy*s, -dx*s+dy*c)
        pts.append((int(round(PIV[0]+dx*c+dy*s)),int(round(PIV[1]-dx*s+dy*c))))
    return a,pts
def ember_fix(a,pts,ramp=(RUST,(190,90,20,255),EM,EM2,EM,(190,90,20,255))):
    """redraw the ember as one unbroken line through the rotated points (sorted along the crack)"""
    if not pts: return a
    pts=sorted(set(pts),key=lambda p:(p[1],p[0]));(x0,y0),(x1,y1)=pts[0],pts[-1]
    n=max(abs(x1-x0),abs(y1-y0))+1
    for k in range(n):
        x=int(round(x0+(x1-x0)*k/max(1,n-1)));y=int(round(y0+(y1-y0)*k/max(1,n-1)))
        if 0<=x<192 and 0<=y<192 and a[y,x,3]: a[y,x]=ramp[min(len(ramp)-1,k*len(ramp)//n)]
    return a
def place(a,px,py):
    """put the 192 working picture on the 160x128 canvas so that the beam end (PIV) lands on (px,py)"""
    ox,oy=int(px-PIV[0]),int(py-PIV[1]);c=np.zeros((H,W,4),np.uint8)
    ys,xs=np.where(a[...,3]>0)
    for y,x in zip(ys,xs):
        yy,xx=y+oy,x+ox
        if 0<=yy<H and 0<=xx<W: c[yy,xx]=a[y,x]
    return c
def lowest(a):
    ys,xs=np.where(a[...,3]>0);m=ys.max();return int(xs[ys==m].mean()),int(m)
def tohead(a):
    ys,xs=np.where(a[...,3]>0);return float(xs.mean()),float(ys.mean())
# poses: angle (counter-clockwise on screen), pivot position; the head swings over the top and comes down head first
IMP_ANG=148
a_imp,e_imp=rot(IMP_ANG)
cxi,byi=lowest(a_imp)            # contact point relative to the working picture
PXI=80-(cxi-PIV[0])              # pivot x so that the contact is at x=80
DIG=9
PYI=G+DIG-(byi-PIV[1])           # pivot y so that the head bottom is DIG below the floor line
def pose(angle,py,dig=0):
    a,e=rot(angle);a=ember_fix(a,e)
    return place(a,PXI,py)
rise=[(-8,G-5),(-20,G-12),(-34,G-20)]
frames=[];dur=[]
def add(c,ms): frames.append(c);dur.append(ms)
def img(c): return Image.fromarray(c)
def draw_chunk(c,x,y,w,h,tilt,flip=1):
    """a square slab chunk tipped up: parallelogram, light top edge, mid front, black outline"""
    im=Image.fromarray(c);d=ImageDraw.Draw(im)
    pts=[(x,y+h),(x+w,y+h-tilt*flip),(x+w,y-tilt*flip),(x,y)]
    d.polygon(pts,fill=MID,outline=BLK)
    d.line([(x,y),(x+w,y-tilt*flip)],fill=LIGHT,width=1)
    return np.array(im)
# frames 0-4: rest, rise, top
rest=pose(0,G-1)
add(rest,180)
for a,py in rise: add(pose(a,py),70)
top=pose(-46,G-26);add(top,260)
# ink brush stroke along the head's arc (top -> slam -> impact), 10-14 px wide, dry and split at the tail
slam_c=pose(70,G-44);imp_c=pose(IMP_ANG,PYI)
def headc(c): return tohead(c)
def brush(path,w0=13,w1=4,tail_split=True):
    im=Image.new('RGBA',(W,H),(0,0,0,0));d=ImageDraw.Draw(im)
    n=len(path)
    for i,(x,y) in enumerate(path):
        r=(w0+(w1-w0)*i/max(1,n-1))/2
        d.ellipse([x-r,y-r*0.8,x+r,y+r*0.8],fill=INK)
    a=np.array(im)
    # dry split tail: the last third loses runs of pixels along the stroke
    if tail_split:
        for i in range(int(n*0.6),n):
            x,y=path[i]
            for dy in range(-7,8):
                for dx in range(-7,8):
                    if 0<=int(y+dy)<H and 0<=int(x+dx)<W and a[int(y+dy),int(x+dx),3] and ((int(y+dy)*3+int(x+dx)*5+i)%4==0): a[int(y+dy),int(x+dx)]=0
    return a
pt=headc(top);ps=headc(slam_c);pi=headc(imp_c)
path=[]
for t in np.linspace(0,1,14): path.append((pt[0]+(ps[0]-pt[0])*t-4*np.sin(np.pi*t),pt[1]+(ps[1]-pt[1])*t))
for t in np.linspace(0,1,8)[1:]: path.append((ps[0]+(pi[0]-ps[0])*t,ps[1]+(pi[1]-ps[1])*t))
def over(base_c,layer,under=False):
    b=base_c.copy();m=layer[...,3]>0
    if under: m=m&(b[...,3]==0)
    b[m]=layer[m];return b
stroke=brush(path)
add(over(slam_c,stroke,under=True),60)          # the fast fall with the stroke behind it
# fade the stroke on the next frame (gone in two frames)
stroke2=stroke.copy();keep=rng.rand(H,W)<0.35;stroke2[~keep]=0
# --- impact: block half a head into the ground
HEAD_H=int(a_imp[...,3].sum(0).max())   # rough
dig=7
def embedded(dig):
    c=pose(IMP_ANG,PYI)
    c[G+2:]=0                                    # what is below the floor line is hidden
    return c
embd=embedded(dig)
def cracks(c,length=1.0):
    im=Image.fromarray(c);d=ImageDraw.Draw(im)
    for (dx,dy) in ((-38,3),(-30,7),(-20,9),(34,2),(38,8),(26,10),(8,12),(-8,12)):
        x1=80+int(dx*length);y1=G+int(dy*length*0.6)
        d.line([(80,G+1),(x1,y1+1)],fill=BLK,width=1)
        d.line([(80,G),(x1,y1)],fill=DG,width=1)
    return np.array(im)
def chunks(c,up=1.0):
    for (x,y,w,h,tl,fl) in ((56,G-8,14,9,int(6*up),1),(44,G-5,10,7,int(4*up),1),(92,G-8,14,9,int(6*up),-1),(106,G-5,10,7,int(4*up),-1)):
        c=draw_chunk(c,x,y,w,h,tl,fl)
    return c
def flash(c):
    im=Image.fromarray(c);d=ImageDraw.Draw(im)
    d.polygon([(80,G-26),(88,G-8),(110,G-14),(94,G-2),(112,G+4),(86,G+3),(80,G+10),(74,G+3),(48,G+4),(66,G-2),(50,G-14),(72,G-8)],fill=EM)
    d.ellipse([80-22,G-11,80+22,G+6],fill=FL)
    d.polygon([(80,G-16),(84,G-6),(96,G-8),(86,G),(94,G+2),(80,G+2),(66,G+2),(74,G),(64,G-8),(76,G-6)],fill=EM2)
    return np.array(im)
def chips(c,frame):
    im=c.copy();rr=np.random.RandomState(7)
    for k in range(12):
        ang=np.deg2rad(rr.uniform(200,340));sp=rr.uniform(16,30)
        t=[0.5,1.0,1.5][frame]
        x=int(80+np.cos(ang)*sp*t);y=int(G-4+np.sin(ang)*sp*t*0.9+ (t*t*6 if frame==2 else 0))
        s=int(rr.randint(2,4));col=(LIGHT,MID,INK,LIGHT)[k%4]
        if 0<=x<W-s and 0<=y<H-s: im[y:y+s,x:x+s]=col
    return im
fc=cracks(embd.copy());fc=chunks(fc,1.0);fc=flash(fc)
# frame: the flash (one frame), with the stroke almost gone
add(over(fc,stroke2,under=True),50)
held=chunks(cracks(embd.copy()),1.0);held=chips(held,0)
held_icon=held.copy()
add(held,250)                                    # IMPACT held 250 ms (icon)
add(chips(chunks(cracks(embd.copy()),0.6),1),70)
add(chips(chunks(cracks(embd.copy()),0.3),2),70)
# --- dust: two or three big flat ink masses rolling out low on both sides, near-black with a mid-grey edge
def mass(c,cx,cy,rx,ry):
    im=Image.new('RGBA',(W,H),(0,0,0,0));d=ImageDraw.Draw(im);d.ellipse([cx-rx,cy-ry,cx+rx,cy+ry],fill=INK);m=np.array(im)[...,3]>0
    e=m&~ndi.binary_erosion(m,iterations=2)
    out=c.copy();free=(out[...,3]==0)|True
    out[m&(c[...,3]==0)]=INK;out[e&(c[...,3]==0)]=EDGE;return out
def dustframe(c,k):
    c=c.copy()
    for side in (-1,1):
        for (off,rx,ry,dy) in ((14,10,6,-1),(26,13,8,0),(40,11,6,1)):
            g=1+k*0.35
            cx=int(80+side*(off*g));c=mass(c,cx,G-ry+dy,int(rx*(1+k*0.15)),max(3,int(ry*(1.2-k*0.12))))
    return c
settled=embd.copy();settled=cracks(settled);settled=chunks(settled,0.0)
for k in range(5): add(dustframe(settled,k),80)
# --- the weapon is spent: it stays planted, the ember dies, it breaks into ink and fades
def ember_dead(c,amt):
    c=c.copy();m=(c[...,0]>c[...,2]+50)&(c[...,3]>0)&(np.arange(H)[:,None]>20)&(np.arange(W)[None,:]<90)&(c[...,0]<=255)
    # only the ember (orange), not the rust pipe: pipe is rust (150,71,19)/(192,114,59)/(114,44,8): keep those
    for y,x in zip(*np.where(m)):
        r,g,b=c[y,x][:3]
        if g>100 and not (abs(int(r)-192)<3 and abs(int(g)-114)<3): c[y,x]=(RUST if amt<0.6 else DG)
    return c
last=dustframe(settled,4)
for i,(frac,ms) in enumerate(((0.0,120),(0.25,100),(0.55,100),(0.85,110))):
    c=ember_dead(last,i/3)
    a=c.copy()
    # the block (not the dust) dissolves: pixels of the weapon get dithered away, drifting ink flecks stay
    wm=(embd[...,3]>0)
    n=(rng.rand(H,W)<frac)&wm
    a[n]=0
    for y,x in zip(*np.where(n)):
        if rng.rand()<0.18:
            yy=y-rng.randint(2,14);xx=x+rng.randint(-5,6)
            if 0<=yy<H and 0<=xx<W and a[yy,xx,3]==0: a[yy,xx]=INK
    if i==3:
        a=dustframe(np.zeros_like(a),4)
        a[(rng.rand(H,W)<0.02)]=0
    add(a,ms)
out='art/pixellab-goblin/raw/blow2/';os.makedirs(out,exist_ok=True)
for i,f in enumerate(frames): Image.fromarray(f).save(out+f'f{i:02d}.png')
np.save(out+'dur.npy',np.array(dur))
icon=held_icon
Image.fromarray(icon).save(out+'icon.png')
cols=8;rows=(len(frames)+cols-1)//cols
sheet=Image.new('RGBA',(cols*164,rows*132),(26,28,36,255))
for k,f in enumerate(frames): sheet.alpha_composite(Image.fromarray(f),((k%cols)*164+2,(k//cols)*132+2))
sheet.save('/tmp/trs/blow2_sheet.png');print(len(frames))
