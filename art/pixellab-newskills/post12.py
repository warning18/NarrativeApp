"""No halo: the brush and the ink stroke without any cream edge. Brush: handle keeps a dark brown outline, wet tip black with a small blue-grey sheen inside. Ink: no cream at all, a few dark grey sheen pixels inside the wet part."""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
O='art/handoff/new-skills/ink_of_death/'
BLK=(13,17,26);BR_OL=(77,43,50);SHEEN=(57,74,80);SHEEN2=(32,46,55)
def ld(p): return np.array(Image.open(p).convert('RGBA'))
def is_cream(a):
    rgb=a[...,:3].astype(int); alpha=a[...,3]>0
    return alpha&(rgb[...,0]>170)&(rgb[...,1]>160)&(rgb[...,2]>135)&(rgb[...,0]-rgb[...,2]<70)&(rgb.sum(2)>500)
def clean_brush(name,src=None):
    a=ld(O+name); a[is_cream(a)]=0
    al=a[...,3]>0; rgb=a[...,:3].astype(int)
    ink=al&(np.abs(rgb-np.array(BLK)).sum(2)<40)
    # the handle/ferrule: everything that is not the black tip; give it a dark brown outline
    handle=al&~ink
    ring=ndi.binary_dilation(handle,structure=ndi.generate_binary_structure(2,1))&~al
    # no outline against the ink tip: only outside the handle's own pixels that are not next to ink
    near_ink=ndi.binary_dilation(ink,iterations=1)
    ring&=~near_ink
    a[ring]=BR_OL+(255,)
    # wet tip: a thin blue-grey sheen inside it, down its left third, and a short second one
    ys,xs=np.nonzero(ink)
    if len(ys):
        y0,y1=ys.min(),ys.max()
        for y in range(y0+4,y1-6):
            row=np.nonzero(ink[y])[0]
            if len(row)>=4 and (y-y0)%3!=2:
                a[y,row.min()+1]=SHEEN+(255,)
                if len(row)>=7 and (y-y0)%6<3: a[y,row.min()+2]=SHEEN2+(255,)
    Image.fromarray(a).save(O+name)
    return a
for n in ('brush_huge_tilt20.png','brush_huge.png'): clean_brush(n)
# ink stroke
a=ld(O+'ink_stroke.png'); 
rgb=a[...,:3].astype(int); cream=(a[...,3]>0)&(rgb[...,0]>170)&(rgb[...,1]>150)&(rgb[...,2]>110)
a[cream]=0
al=a[...,3]>0; H,W=al.shape
# sheen: a few dark grey pixels inside the thick wet part, 3 px under the top edge, every few columns
for x in range(10,70,4):
    col=np.nonzero(al[:,x])[0]
    if len(col)>8:
        y=col.min()+3
        if al[y,x] and al[y+1,x]: a[y,x]=SHEEN+(255,)
        if x%8==2 and al[y+1,x+1]: a[y+1,x+1]=SHEEN2+(255,)
Image.fromarray(a).save(O+'ink_stroke.png')
S=5
for nm,bg in (('dark',(24,22,32,255)),('cream',(255,246,224,255))):
    for f,out in (('ink_stroke.png',f'ink_stroke_x5_on_{nm}.png'),('brush_huge_tilt20.png',f'brush_tilt20_x3_on_{nm}.png')):
        im=Image.open(O+f).convert('RGBA'); s=S if 'ink' in f else 3
        b=Image.new('RGBA',(im.width*s,im.height*s),bg); b.alpha_composite(im.resize((im.width*s,im.height*s),Image.NEAREST)); b.convert('RGB').save(O+out)
print('ok')
