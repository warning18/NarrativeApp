"""Elegant abstract cards, common, four styles: PixelLab draws ONE gesture alone (genK.py g_*); by hand: the crisp card (rounded vellum, a thin dark edge, one hairline), the gesture placed 1:1 behind the item, off-centre and cropped by the card's edge, never below the picture area; the text on bare page. python3 cardR.py"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as ndi
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
R='art/pixellab-cards-boosters/rawC/'; O='art/handoff/card-abstract/'
INK=H('090A14'); VEL=H('FFF6E0')
def load(n): return np.array(Image.open(R+n+'.png').convert('RGBA'))
def crop(a):
    ys,xs=np.where(a[...,3]>0); return a[ys.min():ys.max()+1,xs.min():xs.max()+1].copy()
def rr(h,w,x0,y0,x1,y1,r):
    yy,xx=np.mgrid[0:h,0:w]; ins=(xx>=x0)&(xx<x1)&(yy>=y0)&(yy<y1)
    for cx,cy,sx,sy in ((x0+r,y0+r,-1,-1),(x1-r-1,y0+r,1,-1),(x0+r,y1-r-1,-1,1),(x1-r-1,y1-r-1,1,1)):
        out=((xx-cx)*sx>0)&((yy-cy)*sy>0)&(((xx-cx)**2+(yy-cy)**2)>r*r)
        ins&=~out
    return ins
def gesture(name,fix=None):
    g=load(name); 
    if fix: g=fix(g)
    return crop(g)
def clean_wave(g):
    rgb=g[...,:3].astype(int); pale=(rgb.sum(2)>640)&(np.abs(rgb[...,0]-rgb[...,2])<25)&(g[...,3]>0)      # the pale ghost shapes PixelLab left beside the stroke
    lab,n=ndi.label(pale); g[pale&(lab>0)]=0; return g
def paste_clip(a,s,x,y,clip):
    h,w=s.shape[:2]
    for j in range(h):
        yy=y+j
        if not 0<=yy<a.shape[0]: continue
        for i in range(w):
            xx=x+i
            if 0<=xx<a.shape[1] and s[j,i,3] and clip[yy,xx]: a[yy,xx]=s[j,i]
G={'ink':(gesture('K_g_ink_0_s1'),(30,60)),'wave':(gesture('K_g_wave_0_s1',clean_wave),(-34,56)),'tonga':(gesture('K_g_tonga_0_s1'),(86,56)),'india':(gesture('K_g_india_0_s1'),(-92,54))}
def card(style):
    a=np.zeros((400,216,4),np.uint8); card=rr(400,216,6,6,210,394,14); a[card]=VEL
    pic=np.zeros((400,216),bool); pic[52:241]=True      # UX-2: the gesture runs from y52 to y240 only, the dots (y8..20) and the text zone (y250..392) stay clear
    g,(x,y)=G[style]; paste_clip(a,g,x,y,card&pic)
    # the crisp card: a thin dark outer edge and one hairline inside
    edge=card&~ndi.binary_erosion(card,iterations=2); a[edge]=INK
    hl=rr(400,216,13,13,203,387,9); line=hl&~ndi.binary_erosion(hl,iterations=1); a[line]=H('394A50')
    return a
def mock(a,name='Coutelas de bronze'):
    # UX-2's typographic spec: one axis x=108; slot word y36, item centred (108,148), name baseline 278 (26), fine line y314, number baseline 358 (44), stat word baseline 380
    im=Image.fromarray(a.copy())
    sp=Image.open('/tmp/it/assets/icons/items/sword_t2.png').convert('RGBA'); sp=sp.resize((sp.width*5,sp.height*5),Image.NEAREST)
    im.alpha_composite(sp,(108-sp.width//2,148-sp.height//2))
    d=ImageDraw.Draw(im); M='assets/fonts/Spectral-Medium.ttf'; f=ImageFont.truetype(M,26); f2=ImageFont.truetype(M,44); f3=ImageFont.truetype(M,16)
    ink=(43,35,32,255); mute=(85,76,72,255)
    def centred(t,y,font,fill,anchor='ls',track=0):
        if track:
            w=sum(d.textlength(c,font=font)+track for c in t)-track; x=108-w/2
            for c in t: d.text((x,y),c,font=font,fill=fill,anchor=anchor); x+=d.textlength(c,font=font)+track
        else: d.text((108,y),t,font=font,fill=fill,anchor=anchor[0]+'s' if False else 'ms')
    centred('ARME',41,f3,mute,track=2)
    if d.textlength(name,font=f)<=168: centred(name,278,f,ink)
    else:                       # UX-2: two lines of 22 with leading 26 when one line does not fit
        f22=ImageFont.truetype(M,22); w=name.split(' ',2); l1=' '.join(name.split(' ')[:1]); l2=' '.join(name.split(' ')[1:])
        centred(l1,270,f22,ink); centred(l2,296,f22,ink)
    d.line((84,314,132,314),fill=(120,110,104,255),width=2)
    centred('2',358,f2,ink)
    centred('ATQ',380,f3,mute,track=1.5)
    return np.array(im)
if __name__=='__main__':
    import os; os.makedirs(O,exist_ok=True); out={k:card(k) for k in ('ink','wave','tonga','india')}
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_{k}_common_216x400.png'); Image.fromarray(mock(a)).save(O+f'card_{k}_common_cutlass_mock_216x400.png')
    stone=(36,44,52,255); B=Image.new('RGBA',(4*440+10,820),stone)
    for i,k in enumerate(('ink','wave','tonga','india')): B.alpha_composite(Image.fromarray(mock(out[k])).resize((432,800),Image.NEAREST),(i*440+6,10))
    B.convert('RGB').save('docs/art/boards/card-abstract-common.png'); C=Image.new('RGBA',(4*236+20,430),stone)
    for i,k in enumerate(('ink','wave','tonga','india')): C.alpha_composite(Image.fromarray(mock(out[k])).resize((112,207),Image.LANCZOS).resize((224,414),Image.NEAREST),(i*236+6,8))
    C.convert('RGB').save('docs/art/boards/card-abstract-common-112-at-2x.png'); B.convert('RGB').crop((0,0,880,820)).save('/tmp/r1.png'); B.convert('RGB').crop((880,0,1770,820)).save('/tmp/r2.png'); C.convert('RGB').save('/tmp/r3.png')
