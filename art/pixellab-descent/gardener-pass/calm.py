# Gardener colour pass by code (0 gens): moss to two greens, cloak calmed, beard to three tones.
import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
def h(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))
def calm(src,dst):
    im=np.array(Image.open(src).convert('RGBA')); a=im[...,3]>0; rgb=im[...,:3].astype(int)
    def m(*cols):
        r=np.zeros(a.shape,bool)
        for c in cols: r|=(rgb==h(c)).all(-1)
        return r&a
    # lantern + hand glow protected (warm brights), outline kept
    prot=m('E8C170','F2C14E','FFF6E0','CF573C','BE772B','DE9E41','E7D5B3','C09473')
    yy,xx=np.mgrid[:48,:48]
    beardbox=(xx>=18)&(xx<=30)&(yy>=15)&(yy<=29)
    lant=(xx<=9)&(yy>=20)
    beard=beardbox&m('FFF6E0','A8B5B2','E7D5B3','819796','577277','C09473','394A50')&~lant
    # greens -> two
    out=rgb.copy()
    for c,t in (('A8CA58','75A743'),('19332D','25562E')): out[m(c)]=h(t)
    green=m('25562E','75A743','A8CA58','19332D')
    # cloak region: everything not outline, not protected, not beard, not lantern, not face
    face=(xx>=16)&(xx<=30)&(yy>=9)&(yy<=17)
    cloak=a&~prot&~beard&~lant&~face&~m('090A14','151D28','10141F')
    # majority filter over cloak colours (mode of 3x3 among cloak pixels)
    pal=[h(x) for x in ('4D2B32','7A4841','AD7757','25562E','75A743')]
    brown_map={'602C2C':'4D2B32','341C27':'4D2B32','884B2B':'7A4841','202E37':'4D2B32','394A50':'4D2B32'}
    for k,v in brown_map.items():
        mm=(out==h(k)).all(-1)&cloak; out[mm]=h(v)
    idx=-np.ones(a.shape,int)
    for i,c in enumerate(pal): idx[(out==c).all(-1)&cloak]=i
    new=idx.copy()
    for y in range(48):
        for x in range(48):
            if idx[y,x]<0: continue
            win=idx[max(0,y-1):y+2,max(0,x-1):x+2].ravel(); win=win[win>=0]
            cnt=np.bincount(win,minlength=5)
            # greens only survive if they have a green neighbour pair (kills speckle)
            best=cnt.argmax()
            if cnt[idx[y,x]]>=cnt[best]-0 : best=idx[y,x]
            new[y,x]=best
    for i,c in enumerate(pal): out[(new==i)]=c
    # beard to 3 tones: light / mid / shade
    bl=m('FFF6E0','E7D5B3','C09473'); 
    lum=out.sum(-1)
    for y,x in zip(*np.where(beard)):
        l=rgb[y,x].sum()
        out[y,x]=h('FFF6E0') if l>600 else (h('A8B5B2') if l>400 else h('577277'))
    res=np.dstack([out,im[...,3]]).astype(np.uint8)
    Image.fromarray(res).save(dst)
if __name__=='__main__': calm(sys.argv[1],sys.argv[2])
