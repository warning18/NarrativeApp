"""Manuscript family v3: epic and legendary redrawn by PixelLab (G_*), legendary frame recoloured to gold by hand, rare's warm accents turned blue, common's green specks removed, edges cleaned. python3 cardJ.py"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
import cardI as I
H=I.H; INK=I.INK; R=I.R; O=I.O
def alpha_bbox(a):
    ys,xs=np.where(a[...,3]>0); return xs.min(),xs.max()+1,ys.min(),ys.max()+1
def load(n): return np.array(Image.open(R+n+'.png').convert('RGBA'))
def warm(a):
    rgb=a[...,:3].astype(int); return ((rgb[...,0]-rgb[...,2])>100)&(rgb[...,0]>rgb[...,1]+35)&(a[...,3]>0)
def build():
    out={}
    # common: the v2 common with the last green specks taken out (anything greenish on the vellum)
    c=np.array(Image.open(O+'card_common_216x400_v2.png').convert('RGBA')); rgb=c[...,:3].astype(int)
    g=(rgb[...,1]>rgb[...,0]-4)&(rgb[...,1]>rgb[...,2]+6)&(c[...,3]>0); c[g,:3]=H('FFF6E0')[:3]; c[g&(rgb.sum(2)<560),:3]=H('E7D5B3')[:3]; out['common']=c
    # rare: warm accents (orange, gold) become blue
    r=np.array(Image.open(O+'card_rare_216x400_v2.png').convert('RGBA')); m=warm(r); I.ramp_map(r,m,['202E37','3C5E8B','4F8FBA','73BED3'],lo=60,hi=215); out['rare']=r
    # epic: PixelLab's continuous vine; frame and vine kept, edge straightened
    e=load('G_epic_1_s2'); x0,x1,y0,y1=alpha_bbox(e); out['epic']=I.clean(e,x0+3,x1-3,y0+3,y1-3)
    # legendary: PixelLab's crowned redraw, the blue frame and corners turned into gold leaf, flourishes already gold
    l=load('G_legendary_1_s2'); x0,x1,y0,y1=alpha_bbox(l); l=I.clean(l,x0+3,x1-3,max(y0,3),y1-3)
    rgb=l[...,:3].astype(int); blue=(rgb[...,2]>rgb[...,0]+12)&(l[...,3]>0)
    redm=(rgb[...,0]>rgb[...,2]+40)&(rgb[...,0]>150)&(rgb[...,1]<90)&(l[...,3]>0)      # the red gems stay red
    I.ramp_map(l,blue&~redm,['884B2B','BE772B','DE9E41','F2C14E','E8C170'],lo=15,hi=150)
    out['legendary']=l
    return out
if __name__=='__main__':
    out=build()
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_{k}_216x400_v3.png')
    B=Image.new('RGBA',(4*440,820),(52,60,76,255))
    for i,k in enumerate(('common','rare','epic','legendary')): B.alpha_composite(Image.fromarray(out[k]).resize((432,800),Image.NEAREST),(i*440+4,4))
    B.convert('RGB').save('docs/art/boards/card-manuscript-family-v3.png')
    stone=(36,44,52,255); C=Image.new('RGBA',(4*236+20,434),stone)
    for i,k in enumerate(('common','rare','epic','legendary')): C.alpha_composite(Image.fromarray(out[k]).resize((112,207),Image.LANCZOS).resize((224,414),Image.NEAREST),(i*236+6,10))
    C.convert('RGB').save('docs/art/boards/card-manuscript-112-at-2x-v3.png')
