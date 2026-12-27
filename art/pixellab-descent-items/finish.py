"""Warm the generated armour to the neighbours' iron/leather ramp (luminance transfer), hard alpha, centre; save to handoff."""
import numpy as np, sys
from PIL import Image
IT='/tmp/it/assets/icons/items/'
def lum(c): return 0.3*c[...,0]+0.59*c[...,1]+0.11*c[...,2]
def ramp_of(name):
    a=np.array(Image.open(IT+name+'.png').convert('RGBA')); cols=np.unique(a[a[...,3]>0][:,:3],axis=0)
    return cols[np.argsort(lum(cols.astype(float)))]
def transfer(src,ramp):
    a=np.array(Image.open(src).convert('RGBA')); a[...,3]=np.where(a[...,3]>127,255,0)
    out=a.copy(); rl=lum(ramp.astype(float))
    L=lum(a[...,:3].astype(float))
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            if a[y,x,3]:
                # keep browns (leather) as they are: transfer only the cold pixels (blue >= red)
                r,g,b=a[y,x,:3].astype(int)
                if b>=r-4: out[y,x,:3]=ramp[np.abs(rl-L[y,x]).argmin()]
    return out
def centre(a):
    ys,xs=np.where(a[...,3]>0); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    o=np.zeros_like(a); h,w=a.shape[:2]; cy=(h-(y1-y0))//2; cx=(w-(x1-x0))//2; o[cy:cy+y1-y0,cx:cx+x1-x0]=a[y0:y1,x0:x1]; return o
if __name__=='__main__':
    k,src,nb,out=sys.argv[1:5]
    a=centre(transfer(src,ramp_of(nb))); Image.fromarray(a).save(out)
