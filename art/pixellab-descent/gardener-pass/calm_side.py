# Same pass for the east/west views and their idle strips (no spatial boxes): greens to two, cloak browns to three, majority smoothing.
import sys, numpy as np
from PIL import Image
def h(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))
def calm_frame(im):
    im=im.copy(); a=im[...,3]>0; rgb=im[...,:3].astype(int)
    eq=lambda c:(rgb==h(c)).all(-1)&a
    out=rgb.copy()
    for c,t in (('A8CA58','75A743'),('19332D','25562E')): out[eq(c)]=h(t)
    cloak=np.zeros(a.shape,bool)
    for c,t in {'602C2C':'4D2B32','341C27':'4D2B32','884B2B':'7A4841','4D2B32':'4D2B32','7A4841':'7A4841','AD7757':'AD7757','25562E':'25562E','75A743':'75A743','A8CA58':'75A743','19332D':'25562E'}.items():
        m=eq(c); out[m]=h(t); cloak|=m
    pal=[h(x) for x in ('4D2B32','7A4841','AD7757','25562E','75A743')]
    idx=-np.ones(a.shape,int)
    for i,c in enumerate(pal): idx[(out==c).all(-1)&cloak]=i
    new=idx.copy()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            if idx[y,x]<0: continue
            win=idx[max(0,y-1):y+2,max(0,x-1):x+2].ravel(); win=win[win>=0]
            cnt=np.bincount(win,minlength=5)
            if cnt[idx[y,x]]<cnt.max(): new[y,x]=cnt.argmax()
    for i,c in enumerate(pal): out[new==i]=c
    from scipy import ndimage as ndi
    g=((out==h('25562E')).all(-1)|(out==h('75A743')).all(-1))&a
    lab,n=ndi.label(g,structure=np.ones((3,3)))
    for i in range(1,n+1):
        m=lab==i
        if m.sum()<5:
            for y,x in zip(*np.where(m)):
                win=[tuple(out[yy,xx]) for yy in range(max(0,y-1),y+2) for xx in range(max(0,x-1),x+2) if a[yy,xx] and not g[yy,xx] and out[yy,xx].sum()>90 and tuple(out[yy,xx]) in [h('4D2B32'),h('7A4841'),h('AD7757')]]
                if win: out[y,x]=max(set(win),key=win.count)
    return np.dstack([out,im[...,3]]).astype(np.uint8)
def run(src,dst):
    im=np.array(Image.open(src).convert('RGBA')); w=im.shape[0]
    fr=[calm_frame(im[:,i:i+w]) for i in range(0,im.shape[1],w)]
    Image.fromarray(np.concatenate(fr,1)).save(dst)
if __name__=='__main__': run(sys.argv[1],sys.argv[2])
