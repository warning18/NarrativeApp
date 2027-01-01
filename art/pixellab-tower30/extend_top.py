"""Extend a bonfire plate by 140 rows at the top: each block carried up by its own amount, flat tones one step darker per tier,
slanted ledges, no gradient, no joint across columns. python3 extend_top.py roots|wells"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
kind=sys.argv[1];rng=np.random.RandomState({'roots':11,'wells':23}.get(kind,31))
src={'roots':'art/pixellab-tower30/raw/brut_roots_bonfire_calm3.png','wells':'art/pixellab-tower30/raw/brut_wells_bonfire_final2.png','gal':'art/pixellab-tower30/raw/gal_bonfire_calm.png'}[kind]
dark={'roots':(14,10,14),'wells':(8,12,14),'gal':(10,12,22)}[kind]
a=np.array(Image.open(src).convert('RGB')).astype(float);H0,W=a.shape[:2];N=140;H=H0+N
out=np.zeros((H,W,3));out[:]=dark;out[N:]=a
prof=ndi.median_filter(np.median(a[0:6],axis=0),size=(5,1))
d=np.abs(np.diff(prof,axis=0)).sum(1);br=[0]
for x in np.where(d>40)[0]:
    if x+1-br[-1]>=10: br.append(x+1)
br.append(W)
# split very wide segments
seg=[]
for s in range(len(br)-1):
    x0,x1=br[s],br[s+1]
    if x1-x0>80: m=x0+int((x1-x0)*rng.uniform(0.35,0.65));seg+=[(x0,m),(m,x1)]
    else: seg.append((x0,x1))
def is_orange(c): return c[0]>c[1]+25 and c[0]>c[2]+35
for (x0,x1) in seg:
    c=np.median(prof[x0:x1],axis=0);orange=is_orange(c)
    # 1) the plate's own top darkens by one flat step (0.88) up from a row of this block's own (plate rows 165..215)
    step=N+int(rng.randint(25,75))
    out[N:step,x0:x1]=out[N:step,x0:x1]*0.88
    # 2) tier A: the block carries up by its own amount with the SAME colours as the plate's top row (no join)
    top=N
    hA=32 if orange else int(rng.randint(15,60))
    nt=max(0,top-hA)
    for x in range(x0,x1):
        out[nt:top,x]=prof[x]*0.88
    slope=rng.choice([-1,1])*(rng.uniform(0.35,0.8) if kind!='roots' else rng.uniform(0.15,0.35))
    def ledge(nt,top,col,x0,x1,slope):
        for x in range(x0,x1):
            yt=int(round(nt+slope*(x-(x0+x1)/2)));yt=max(0,min(top,yt))
            out[yt:top,x]=col
            if 0<yt<top-1: out[yt,x]=np.clip(col*1.3+4,0,255)
        out[nt:top,x0]=out[nt:top,x0]*0.75
    # tier A closes with a slanted ledge of its own colour
    for x in range(x0,x1):
        yt=int(round(nt+slope*(x-(x0+x1)/2)));yt=max(0,min(top,yt))
        out[nt:yt,x]=dark if False else out[nt:yt,x]
    top=nt
    tones=[0.62,0.42,0.26] if not orange else [None,0.4,0.24]
    for k,t in enumerate(tones):
        if top<=0: break
        col=(np.array(dark)*2.2+np.array([5,4,5])) if t is None else c*t
        h=int(rng.randint(20,60)); h=top if k==2 else h
        nt=max(0,top-h);sl=rng.choice([-1,1])*(rng.uniform(0.35,0.9) if kind!='roots' else rng.uniform(0.15,0.4))
        ledge(nt,top,col,x0,x1,sl);top=nt
# tiny lit openings, very high, inside the darkest tier
spots=[(118,22),(251,58)] if kind=='roots' else [(214,30),(60,70)]
for (x,y) in spots:
    out[y:y+3,x:x+2]=(246,186,80)
Image.fromarray(np.clip(out,0,255).astype('uint8')).save(f'art/pixellab-tower30/raw/bonfire_{kind}_tall2.png')
print(kind,seg)
