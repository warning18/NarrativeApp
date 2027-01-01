"""Hand cut of the four goblin weapon stills (same recipe as the hammer): three flat greys, rust reduced to one or two streaks, no white edges, then per-weapon shape edits."""
import sys,numpy as np
from PIL import Image
from scipy import ndimage as ndi
BLK=(0,0,0);LIGHT=(163,179,186);MID=(89,100,109);DARK=(42,45,52);RUST=(150,71,19);RUSTL=(192,114,59);RUSTD=(114,44,8)
def load(n): return np.array(Image.open(f'art/pixellab-goblin/raw/{n}_first_11.png').convert('RGBA')).astype(int)
def kinds(a):
    r,g,b,al=[a[...,i] for i in range(4)]
    lum=(r+g+b)/3
    op=al>0
    ember=op&(r>g+50)&(r>170)&(g>90)          # bright orange / yellow
    rust=op&(r>g+18)&(r>b+25)&~ember
    k=np.zeros(a.shape[:2],int)
    k[op]=3
    k[op&(lum<22)]=1                           # outline
    k[op&(lum>=22)&(lum<75)]=2                 # dark
    k[op&(lum>=75)&(lum<135)]=3               # mid
    k[op&(lum>=135)]=4                         # light
    k[rust]=5;k[ember]=6
    return k
def keep_rust(k,n=2,min_size=5):
    lab,nl=ndi.label(k==5,structure=np.ones((3,3)))
    sizes=ndi.sum(k==5,lab,range(1,nl+1));order=np.argsort(sizes)[::-1]
    keep=set(order[:n]+1)
    for l in range(1,nl+1):
        if l not in keep: k[lab==l]=3
    return k
def render(k):
    col={1:BLK,2:DARK,3:MID,4:LIGHT,5:RUST,6:None}
    H,W=k.shape;o=np.zeros((H,W,4),int)
    for y in range(H):
        for x in range(W):
            c=k[y,x]
            if c in (1,2,3,4,5): o[y,x]=(*col[c],255)
    return o

def base_flat(n):
    """flatten to three greys + outline; all orange/brown removed to mid grey (ember and rust are drawn by hand afterwards)"""
    a=load(n);k=kinds(a)
    k[(k==5)|(k==6)]=3
    return k
def to_img(k,extra=None):
    o=render(k)
    if extra:
        for (x,y,c) in extra:
            if 0<=x<64 and 0<=y<64: o[y,x]=(*c,255)
    return Image.fromarray(o.astype('uint8'))
def line(pts,c,th=1):
    out=[]
    for (x0,y0),(x1,y1) in zip(pts[:-1],pts[1:]):
        n=max(abs(x1-x0),abs(y1-y0))+1
        for i in range(n):
            x=round(x0+(x1-x0)*i/max(1,n-1));y=round(y0+(y1-y0)*i/max(1,n-1))
            for dx in range(th):
                for dy in range(th): out.append((x+dx,y+dy,c))
    return out
def rm_thin(k):
    """remove 1-px black lines surrounded by transparency (strings)"""
    b=(k==1);op=k>0
    for y in range(1,63):
        for x in range(1,63):
            if b[y,x]:
                nb=[(yy,xx) for yy in range(y-1,y+2) for xx in range(x-1,x+2) if (yy,xx)!=(y,x) and op[yy,xx] and not b[yy,xx]]
                if not nb: k[y,x]=0
    return k
