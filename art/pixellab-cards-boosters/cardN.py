"""Four style cards (common): PixelLab draws the card front with its border (genJ.py); by hand: the empty interior filled with vellum, and the three framed areas (picture window, name band, text panel) drawn inside, same boxes in all four. python3 cardN.py"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
R='art/pixellab-cards-boosters/rawC/'; O='art/handoff/card-styles/'
INK=H('090A14'); VEL=H('FFF6E0'); VEL2=H('E7D5B3'); VEL3=H('D7B594')
WIN=(28,40,188,232); BAND=(28,238,188,272); PANEL=(28,278,188,364)
def rect(a,b,c,t=1):
    x0,y0,x1,y1=b
    a[y0:y0+t,x0:x1]=c; a[y1-t:y1,x0:x1]=c; a[y0:y1,x0:x0+t]=c; a[y0:y1,x1-t:x1]=c
def frames(a,accent,dark):
    # the picture window: a plain warm ground, an ink frame, a thin accent line inside, light from the top left
    x0,y0,x1,y1=WIN; a[y0:y1,x0:x1]=VEL2
    a[y0+2:y0+5,x0+2:x1-2]=VEL3; a[y0+2:y1-2,x0+2:x0+5]=VEL3          # shade on the top and left
    rect(a,WIN,INK,2); rect(a,(x0+3,y0+3,x1-3,y1-3),accent,1)
    # the name band: a darker ground between ink lines
    x0,y0,x1,y1=BAND; a[y0:y1,x0:x1]=VEL3; rect(a,BAND,INK,2); a[y0+2:y0+4,x0+2:x1-2]=VEL2
    # the text panel: plain vellum, a thin outline and an accent line
    x0,y0,x1,y1=PANEL; a[y0:y1,x0:x1]=VEL; rect(a,PANEL,INK,2); rect(a,(x0+3,y0+3,x1-3,y1-3),accent,1)
    return a
def fill_interior(a,inner):
    # only the transparent hole connected to the middle of the card is filled; the border stays as drawn
    hole=a[...,3]==0; lab,_=ndi.label(hole); l=lab[200,108]
    if l: a[lab==l]=VEL
    x0,y0,x1,y1=inner; sub=a[y0:y1,x0:x1]; sub[sub[...,3]==0]=VEL
def cleaned(n,inner,fix=None):
    a=np.array(Image.open(R+n+'.png').convert('RGBA'))
    if fix: fix(a)
    fill_interior(a,inner); return a
def ink_border(a):
    al=a[...,3]>0; d=ndi.distance_transform_edt(al); rng=np.random.default_rng(5)
    noise=ndi.gaussian_filter(rng.normal(0,1,a.shape[:2]),3)*14
    w=13+noise
    band=(d<w)&al; edge=(d>=w-3)&(d<w+0.5)&al&(rng.random(a.shape[:2])<0.5)
    a[(band)|edge]=INK
    return a
def make():
    out={}
    ink=cleaned('J_ink_1_s2',(18,18,198,382)); ink=ink_border(ink)
    out['ink']=frames(ink,H('4D2B32'),INK)
    out['tonga']=frames(cleaned('J_tonga_0_s2',(24,24,192,376)),H('7A4841'),INK)
    out['india']=frames(cleaned('J_india_0_s2',(18,18,198,382)),H('3C5E8B'),INK)
    def wave_fix(a):
        # the scroll at the top and the stray cut are covered with vellum inside the border
        sub=a[16:72,16:200]; lum=0.3*sub[...,0]+0.59*sub[...,1]+0.11*sub[...,2]; sub[lum>140]=VEL
    wv=cleaned('J_wave_3_s4',(18,18,198,382),wave_fix)
    # a thicker deep blue border: the pale pixels in the outer 18 px become Prussian blue, a dark line inside
    yy,xx=np.mgrid[0:400,0:216]; ring=(xx<18)|(xx>=198)|(yy<18)|(yy>=382)
    rgb=wv[...,:3].astype(int); sat=rgb.max(2)-rgb.min(2); pale=(rgb.sum(2)>560)&(sat<60)&(wv[...,3]>0)
    wv[ring&pale]=H('3C5E8B')
    inner=(xx>=18)&(xx<20)&(yy>=18)&(yy<382)|((xx>=196)&(xx<198)&(yy>=18)&(yy<382))|((yy>=18)&(yy<20)&(xx>=18)&(xx<198))|((yy>=380)&(yy<382)&(xx>=18)&(xx<198))
    wv[inner&(wv[...,3]>0)]=H('202E37')
    out['wave']=frames(wv,H('3C5E8B'),INK)
    return out
if __name__=='__main__':
    import os; os.makedirs(O,exist_ok=True)
    out=make(); stone=(36,44,52,255)
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_{k}_common_216x400.png')
    B=Image.new('RGBA',(4*440,420+210*2+20),stone)
    for i,k in enumerate(('ink','wave','tonga','india')):
        im=Image.fromarray(out[k]); B.alpha_composite(im,(i*440+10,10)); B.alpha_composite(im.resize((112,207),Image.LANCZOS),(i*440+250,10)); B.alpha_composite(im.resize((224,414),Image.NEAREST).resize((112,207),Image.NEAREST),(i*440+250,10)) if False else None
    B.convert('RGB').save('docs/art/boards/card-styles-common.png')
    C=Image.new('RGBA',(4*236+20,430),stone)
    for i,k in enumerate(('ink','wave','tonga','india')): C.alpha_composite(Image.fromarray(out[k]).resize((112,207),Image.LANCZOS).resize((224,414),Image.NEAREST),(i*236+6,8))
    C.convert('RGB').save('docs/art/boards/card-styles-common-112-at-2x.png'); B.convert('RGB').crop((0,0,1760,420)).save('/tmp/cn1.png'); C.convert('RGB').save('/tmp/cn2.png')
