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
# frames 0-4: rest, rise, top
rest=pose(0,G-1)
add(rest,180)
for a,py in rise: add(pose(a,py),70)
top=pose(-46,G-26);add(top,260)
# ink brush stroke along the head's arc (top -> slam -> impact), 10-14 px wide, dry and split at the tail
slam_c=pose(70,G-44);imp_c=pose(IMP_ANG,PYI)
def headc(c): return tohead(c)
def brush(path,wmax=13):
    """long tapered brush stroke along the arc: thin start, thick belly, dry split tail"""
    im=Image.new('RGBA',(W,H),(0,0,0,0));d=ImageDraw.Draw(im);n=len(path)
    for i,(x,y) in enumerate(path):
        t=i/max(1,n-1);w=wmax*np.sin(np.pi*min(1,t*1.25+0.05))**0.7 if t<0.8 else wmax*0.55*(1-t)/0.2
        r=max(1.0,w/2);d.ellipse([x-r,y-r,x+r,y+r],fill=(9,10,20,255))
    a=np.array(im)
    for i in range(int(n*0.72),n):          # dry split tail: strands with gaps
        x,y=path[i]
        for dy in range(-8,9):
            for dx in range(-8,9):
                yy,xx=int(y+dy),int(x+dx)
                if 0<=yy<H and 0<=xx<W and a[yy,xx,3] and ((yy+xx*2+i)%3==0 or (yy*3+xx+i)%5==0): a[yy,xx]=0
    m=a[...,3]>0;edge=m&~ndi.binary_erosion(m,iterations=2)
    for y,x in zip(*np.where(edge)):
        if (y*5+x*3)%4!=0: a[y,x]=EDGE
    return a
rise_h=[headc(pose(a,py)) for a,py in rise]
pt=headc(top);ps=headc(slam_c);pi=headc(imp_c)
path=[(x-2,y) for (x,y) in rise_h]+[]
path.append(pt)
for t in np.linspace(0,1,14)[1:]: path.append((pt[0]+(ps[0]-pt[0])*t-4*np.sin(np.pi*t),pt[1]+(ps[1]-pt[1])*t))
for t in np.linspace(0,1,8)[1:]: path.append((ps[0]+(pi[0]-ps[0])*t,ps[1]+(pi[1]-ps[1])*t))
def over(base_c,layer,under=False):
    b=base_c.copy();m=layer[...,3]>0
    if under: m=m&(b[...,3]==0)
    b[m]=layer[m];return b
stroke=brush(path)
add(over(slam_c,stroke,under=True),60)          # the fast fall with the stroke behind it
slam2=pose(112,(G-44+0)//2-2)
stroke_b=stroke.copy();keepb=rng.rand(H,W)<0.85;stroke_b[~keepb]=0
add(over(slam2,stroke_b,under=True),45)
# fade the stroke on the next frame (gone in two frames)
stroke2=stroke.copy();keep=rng.rand(H,W)<0.35;stroke2[~keep]=0
# ================= impact from the generated ground still (art/pixellab-goblin/raw/impact_ground_41.png) =================
SC=0.62
still_im=resample(Image.open('art/pixellab-goblin/raw/impact_ground_41.png').convert('RGBA'),int(160*SC),int(128*SC))
still=np.array(still_im)
GI=86;DIG=12
OXs=80-int(78*SC);OYs=GI-int(64*SC)
canvas_still=np.zeros((H,W,4),np.uint8)
ys,xs=np.where(still[...,3]>0)
for y,x in zip(ys,xs):
    yy=y+OYs;xx=x+OXs
    if 0<=yy<H and 0<=xx<W: canvas_still[yy,xx]=still[y,x]
lum=canvas_still[...,:3].sum(2)
light=(canvas_still[...,3]>0)&(lum>120)
canvas_still[light,:3]=(canvas_still[light,:3]*0.70).astype(np.uint8)   # the floor greys one value darker than our block
lum=canvas_still[...,:3].sum(2)
lab,nl=ndi.label(canvas_still[...,3]>0,structure=np.ones((3,3)))
chipmask=np.zeros((H,W),bool)
for l in range(1,nl+1):
    m=lab==l
    if m.sum()<40 and np.where(m)[0].mean()<GI-8: chipmask|=m
inkmask=(canvas_still[...,3]>0)&(lum<120)&(np.arange(H)[:,None]>GI+8)&~chipmask
base_still=canvas_still.copy();base_still[chipmask]=0;base_still[inkmask]=0
chips_layer=np.zeros_like(canvas_still);chips_layer[chipmask]=canvas_still[chipmask]
ink_layer=np.zeros_like(canvas_still);ink_layer[inkmask]=canvas_still[inkmask]
def shift_layer(l,dx,dy):
    return np.roll(np.roll(l,dy,0),dx,1)
def stretch_x(l,f):
    o=np.zeros_like(l)
    for x in range(W):
        sx=int(round(80+(x-80)/f))
        if 0<=sx<W: o[:,x]=l[:,sx]
    return o
# our block: planted head first, a third of it in the ground
PYI2=GI+DIG-(byi-PIV[1])
blk=pose(IMP_ANG,PYI2)
CL=GI+DIG-4
blk_cut=blk.copy();blk_cut[CL:]=0               # what is below the broken floor lip is hidden
# jagged lip: a few square floor chips over the join
lip=np.zeros_like(blk);front=base_still.copy();front[:CL]=0;lip=front
def comp(*ls):
    c=np.zeros((H,W,4),np.uint8)
    for l in ls:
        m=l[...,3]>0;c[m]=l[m]
    return c
held=comp(base_still,ink_layer,chips_layer,blk_cut,lip)
icon=held.copy()
# --- frames
# flash: the whole impact area flat white for one frame
fm=(held[...,3]>0);flash=np.zeros_like(held);flash[fm]=FL
add(over(flash,stroke2,under=True) if False else flash,45)
# burst: ink stretched out, chips higher
burst=comp(base_still,stretch_x(ink_layer,1.18),shift_layer(chips_layer,0,-8),blk_cut,lip)
add(burst,60)
add(held,250)                                       # IMPACT held 250 ms
fall1=comp(base_still,stretch_x(ink_layer,1.08),shift_layer(chips_layer,0,9),blk_cut,lip);add(fall1,70)
fall2=comp(base_still,ink_layer,shift_layer(chips_layer,0,20),blk_cut,lip);add(fall2,70)
# eaten away from the edges, ember dying
def ember_die(c,k):
    c=c.copy();m=(c[...,0]>c[...,2]+60)&(c[...,1]<200)&(c[...,3]>0)&(np.arange(H)[:,None]>40)&(np.arange(H)[:,None]<GI+DIG)
    for y,x in zip(*np.where(m)):
        r,g,b=c[y,x][:3]
        if not (abs(int(r)-192)<3 and abs(int(g)-114)<3) and not (abs(int(r)-150)<3 and abs(int(g)-71)<3) and not (abs(int(r)-114)<3 and abs(int(g)-44)<3): c[y,x]=RUST if k<2 else DG
    return c
cur=comp(base_still,ink_layer,blk_cut,lip)
mask=cur[...,3]>0
dist=ndi.distance_transform_edt(np.pad(mask,1))[1:-1,1:-1]
nz=rng.rand(H,W)*3.5
for k,thr in enumerate((2.5,5.5,9,14,99)):
    f=ember_die(cur,k)
    kill=(dist+nz)<thr if thr<90 else np.ones_like(mask)
    f[kill]=0
    # drifting ink flecks from the eaten edge
    for y,x in zip(*np.where(kill&mask)):
        if rng.rand()<0.05:
            yy=y-rng.randint(3,16);xx=x+rng.randint(-6,7)
            if 0<=yy<H and 0<=xx<W: f[yy,xx]=INK if rng.rand()<.7 else EDGE
    add(f,90 if k<4 else 60)
out='art/pixellab-goblin/raw/blow3/';os.makedirs(out,exist_ok=True)
import glob
for f in glob.glob(out+'*'): os.remove(f)
for i,f in enumerate(frames): Image.fromarray(f).save(out+f'f{i:02d}.png')
np.save(out+'dur.npy',np.array(dur));Image.fromarray(icon).save(out+'icon.png')
print(len(frames),sum(dur))
