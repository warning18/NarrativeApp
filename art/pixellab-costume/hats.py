"""Repaint the hats of the image-to-image characters by code: straw drum crowns (3x) and flat red slabs (2x). python3 hats.py"""
import json,random,numpy as np
from PIL import Image
def hx(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=hx('090A14')
J=json.load(open('art/pixellab-costume/jobs.json'))
def last(k):return Image.open(f'art/pixellab-costume/raw/{k}_{len(J[k])-1}.png').convert('RGBA')
def hardalpha(im):
    a=np.array(im);a[...,3]=np.where(a[...,3]>=128,255,0);return Image.fromarray(a)
def straw_mask(a):
    r,g,b=a[...,0].astype(int),a[...,1].astype(int),a[...,2].astype(int)
    return (a[...,3]>0)&(r>150)&(g>110)&(b<150)&(r-b>40)
def red_mask(a):
    r,g,b=a[...,0].astype(int),a[...,1].astype(int),a[...,2].astype(int)
    return (a[...,3]>0)&(r>150)&(g<120)&(b<130)
def crown(k,seed):
    im=hardalpha(last(k));a=np.array(im);m=straw_mask(a)
    rows=np.where(m.any(1))[0];top=rows.min();yb=min(rows.max(),top+22)
    m2=m.copy();m2[yb+1:]=False
    ys,xs=np.where(m2);cx=(xs.min()+xs.max())//2;hw=(xs.max()-xs.min())//2
    # clear the old hat (straw pixels and their dark outline neighbours in the top rows)
    from scipy import ndimage as ndi
    area=ndi.binary_dilation(m2,iterations=2)
    keep=a[...,3]>0
    # the face must survive: only clear straw-coloured and ink pixels above the brow line
    brow=yb-1
    for y in range(0,brow+1):
        for x in range(a.shape[1]):
            if area[y,x] and (m2[y,x] or tuple(a[y,x,:3])[0]<60):a[y,x]=(0,0,0,0)
    rnd=random.Random(seed);H=10;hb=yb-1
    for i,y in enumerate(range(hb-H+1,hb+1)):
        t=i/(H-1);half=int(hw*(0.82+0.28*(1-t)))   # wider at the top
        for x in range(cx-half,cx+half+1):
            if not(0<=x<a.shape[1]):continue
            c=hx('DE9E41') if (x+y)%3 else hx('BE772B')
            if (x*2+y*3)%7==0:c=hx('E8C170')
            if x==cx-half:c=hx('884B2B')
            a[y,x]=c
        for xx in (cx-half-1,cx+half+1):
            if 0<=xx<a.shape[1]:a[y,xx]=INK
    top_y=hb-H+1
    for x in range(cx-int(hw*1.1),cx+int(hw*1.1)+1):a[top_y-1,x]=INK
    for x in range(cx-int(hw*1.1),cx+int(hw*1.1)+1):                       # ragged fibres sticking up
        if rnd.random()<0.8:
            h=rnd.randrange(1,4)
            for q in range(h):
                if top_y-2-q>=0:a[top_y-2-q,x]=hx('DE9E41') if q%2==0 else hx('E8C170')
    for x in range(cx-hw,cx+hw+1):                                          # spotted band
        a[hb-1,x]=hx('4D2B32');a[hb,x]=hx('341C27')
        if x%2:a[hb-1,x]=hx('E8C170')
    for x in (cx-hw//2,cx+hw//2):a[top_y+3,x]=hx('FFF6E0');a[top_y+3,x+1]=hx('E7EBE9')
    out=Image.fromarray(a);out.save(f'art/pixellab-costume/hats/{k}.png');return out
def slab(k):
    im=hardalpha(last(k));a=np.array(im);m=red_mask(a)
    rows=np.where(m.any(1))[0];top=rows.min();yb=min(rows.max(),top+16)
    m2=m.copy();m2[yb+1:]=False
    ys,xs=np.where(m2);x0,x1=xs.min(),xs.max();cx=(x0+x1)//2
    from scipy import ndimage as ndi
    area=ndi.binary_dilation(m2,iterations=2)
    for y in range(0,yb+1):
        for x in range(a.shape[1]):
            if area[y,x] and (m2[y,x] or a[y,x,0]<60):a[y,x]=(0,0,0,0)
    # slab sits where the old brim was
    ys2=np.where(m2.any(1))[0];brim_y=int(np.median(np.where(m2)[0]))+2
    H=5;t0=brim_y-H+1
    for i,y in enumerate(range(t0,t0+H)):
        for x in range(x0-1,x1+2):
            c=hx('A53030')
            if i==0:c=hx('CF573C')
            if i>=H-2:c=hx('752438')
            a[y,x]=c
        a[y,x0-2]=INK;a[y,x1+2]=INK
    for x in range(x0-1,x1+2):a[t0-1,x]=INK;a[t0+H,x]=INK
    out=Image.fromarray(a);out.save(f'art/pixellab-costume/hats/{k}.png');return out
if __name__=='__main__':
    import os;os.makedirs('art/pixellab-costume/hats',exist_ok=True)
    for k,sd in (('3a',1),('3b',2),('3c',3)):crown(k,sd)
    for k in ('2b','2c'):slab(k)
    W=Image.new('RGB',(5*260,260),(40,50,50))
    for i,k in enumerate(('3a','3b','3c','2b','2c')):
        im=Image.open(f'art/pixellab-costume/hats/{k}.png');t=Image.new('RGBA',im.size,(40,50,50,255));t.alpha_composite(im);W.paste(t.convert('RGB').resize((256,256),Image.NEAREST),(i*260,0))
    W.save('/tmp/hats.png')
