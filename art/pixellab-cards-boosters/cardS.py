"""Ink card, four rarities by hand from PixelLab's brush circle (K_g_ink): common thin and open, rare deep blue, epic deep violet thicker with a second dry stroke inside, legendary black with a broken matte gold-leaf pass; the shape changes too. Item centred in the circle with a light halo. 0 gens. python3 cardS.py"""
import sys,math; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as ndi
import cardR as C
H=C.H; INK=C.INK; VEL=C.VEL; O='art/handoff/card-ink-rarities/'
g=C.load('K_g_ink_0_s1'); lumv=0.3*g[...,0]+0.59*g[...,1]+0.11*g[...,2]
ring=(lumv<110)&(g[...,3]>0); red=(g[...,0]>150)&(g[...,1]<110)&(g[...,3]>0)&~ring
ys,xs=np.where(ring); cy,cx=(ys.min()+ys.max())/2,(xs.min()+xs.max())/2; rad=(xs.max()-xs.min())/2
yy,xx=np.mgrid[0:g.shape[0],0:g.shape[1]]; ang=(np.degrees(np.arctan2(yy-cy,xx-cx))+360)%360
def wedge(m,a0,a1): return m&~((ang>=a0)&(ang<=a1))
def rgba(mask,col,shape=g.shape[:2]):
    o=np.zeros(shape+(4,),np.uint8); o[mask]=col; return o
def ramp(mask,cols):
    l=lumv; lo,hi=l[mask].min(),l[mask].max(); o=np.zeros(g.shape,np.uint8); r=np.array([H(c)[:3] for c in cols]); idx=np.clip(((l-lo)/max(1,hi-lo)*len(cols)).astype(int),0,len(cols)-1)
    o[mask,:3]=r[idx][mask]; o[mask,3]=255; return o
def variants():
    v={}
    thin=ndi.binary_erosion(ring,iterations=3); c=wedge(thin,185,262); o=rgba(c,INK); o[red]=g[red]; v['common']=o                  # thin and open
    r=wedge(ring,205,245); v['rare']=ramp(r,['253A5E','3C5E8B','4F8FBA'])                                                           # deep blue, a small opening where the handle is
    thick=ndi.binary_dilation(ring,iterations=2)&(yy>=0); e=wedge(thick,200,250); o=ramp(e,['241527','402751','7A367B'])
    # a second dry stroke inside: the ring reduced, thinned, three quarters of the turn
    small=np.array(Image.fromarray((ndi.binary_erosion(ring,iterations=4)*255).astype(np.uint8)).resize((int(g.shape[1]*0.72),int(g.shape[0]*0.72)),Image.NEAREST))>0
    inner=np.zeros(g.shape[:2],bool); h,w=small.shape; oy,ox=int(cy-h/2),int(cx-w/2); inner[oy:oy+h,ox:ox+w]=small
    inner=wedge(inner,20,120)&wedge(inner,200,250)
    o[inner,:3]=H('A23E8C')[:3]; o[inner,3]=255; v['epic']=o
    l=wedge(ring,215,240); o=rgba(l,INK)
    rng=np.random.default_rng(4); streak=ndi.gaussian_filter(rng.normal(0,1,g.shape[:2]),2)
    seg=((ang>=25)&(ang<=95))|((ang>=275)&(ang<=320))
    gold=l&seg&(streak>0.05)
    r3=np.array([H(cc)[:3] for cc in ('BE772B','DE9E41','F2C14E')]); idx=np.clip(((streak+1.2)/2.4*3).astype(int),0,2)
    o[gold,:3]=r3[idx][gold]; v['legendary']=o
    return v
def crop_nz(a):
    ys,xs=np.where(a[...,3]>0); return a[ys.min():ys.max()+1,xs.min():xs.max()+1].copy(),(xs.min(),ys.min())
HAIR={'common':'394A50','rare':'3C5E8B','epic':'7A367B','legendary':'DE9E41'}
def card(tier,sprite):
    a=np.zeros((400,216,4),np.uint8); card=C.rr(400,216,6,6,210,394,14); a[card]=VEL
    pic=np.zeros((400,216),bool); pic[52:241]=True
    # the circle centred on (108,148)
    ox,oy=108-int(round(cx)),148-int(round(cy)); s=sprite
    for j in range(s.shape[0]):
        for i in range(s.shape[1]):
            if s[j,i,3]:
                x,y=i+ox,j+oy
                if 0<=x<216 and 0<=y<400 and card[y,x] and pic[y,x]: a[y,x]=s[j,i]
    edge=card&~ndi.binary_erosion(card,iterations=2); a[edge]=INK
    hl=C.rr(400,216,13,13,203,387,9); a[hl&~ndi.binary_erosion(hl,iterations=1)]=H(HAIR[tier])
    return a
def mock(a,name,num='2'):
    im=Image.fromarray(a.copy())
    sp=Image.open('/tmp/it/assets/icons/items/sword_t2.png').convert('RGBA'); sp=sp.resize((sp.width*5,sp.height*5),Image.NEAREST)
    al=np.array(sp)[...,3]>0; halo=ndi.binary_dilation(al,iterations=3); hl=np.zeros(sp.size[::-1]+(4,),np.uint8); hl[halo]=VEL
    pos=(108-sp.width//2,148-sp.height//2); im.alpha_composite(Image.fromarray(hl),pos); im.alpha_composite(sp,pos)
    d=ImageDraw.Draw(im); M='assets/fonts/Spectral-Medium.ttf'; f=ImageFont.truetype(M,26); f22=ImageFont.truetype(M,22); f2=ImageFont.truetype(M,44); f3=ImageFont.truetype(M,16)
    ink=(43,35,32,255); mute=(85,76,72,255)
    def centred(t,y,font,fill,track=0):
        if track:
            w=sum(d.textlength(c,font=font)+track for c in t)-track; x=108-w/2
            for c in t: d.text((x,y),c,font=font,fill=fill,anchor='ls'); x+=d.textlength(c,font=font)+track
        else: d.text((108,y),t,font=font,fill=fill,anchor='ms')
    centred('ARME',41,f3,mute,2)
    if d.textlength(name,font=f)<=168: centred(name,278,f,ink)
    else: p=name.split(' '); k=len(p)//2 if len(p)>2 else 1; centred(' '.join(p[:k]),270,f22,ink); centred(' '.join(p[k:]),296,f22,ink)
    d.line((84,314,132,314),fill=(120,110,104,255),width=2); centred(num,358,f2,ink); centred('ATQ',380,f3,mute,1.5)
    return np.array(im)
if __name__=='__main__':
    import os; os.makedirs(O,exist_ok=True); V=variants(); names={'common':'Coutelas','rare':'Coutelas fin','epic':'Coutelas de bronze noirci','legendary':"Coutelas d'aube"}; nums={'common':'2','rare':'3','epic':'5','legendary':'8'}
    out={k:card(k,V[k]) for k in V}
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_ink_{k}_216x400.png'); Image.fromarray(mock(a,names[k],nums[k])).save(O+f'card_ink_{k}_cutlass_mock_216x400.png')
    stone=(36,44,52,255); order=('common','rare','epic','legendary'); B=Image.new('RGBA',(4*440+10,820),stone)
    for i,k in enumerate(order): B.alpha_composite(Image.fromarray(mock(out[k],names[k],nums[k])).resize((432,800),Image.NEAREST),(i*440+6,10))
    B.convert('RGB').save('docs/art/boards/card-ink-rarities.png'); Cc=Image.new('RGBA',(4*236+20,430),stone)
    for i,k in enumerate(order): Cc.alpha_composite(Image.fromarray(mock(out[k],names[k],nums[k])).resize((112,207),Image.LANCZOS).resize((224,414),Image.NEAREST),(i*236+6,8))
    Cc.convert('RGB').save('docs/art/boards/card-ink-rarities-112-at-2x.png'); B.convert('RGB').crop((0,0,880,820)).save('/tmp/s1.png'); B.convert('RGB').crop((880,0,1770,820)).save('/tmp/s2.png'); Cc.convert('RGB').save('/tmp/s3.png')
