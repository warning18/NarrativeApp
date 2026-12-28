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
rr_=np.hypot(yy-cy,xx-cx)
def variants():
    v={}
    rmin,rmax=rr_[ring].min(),rr_[ring].max()
    # common: the ring thinned, the broken right side mended (a closing), open on the lower left; the red dab brought near the circle
    thin=ndi.binary_closing(ndi.binary_erosion(ring,iterations=2),iterations=3)&ndi.binary_dilation(ring,iterations=1)
    c=wedge(thin,185,262); o=rgba(c,INK)
    ra=np.radians(215); dx,dy=int(round(cx+(rmax+9)*np.cos(ra))),int(round(cy+(rmax+9)*np.sin(ra)))
    o[dy-1:dy+2,dx-1:dx+2]=H('CF573C'); v['common']=o
    # rare: deep blue, a small opening where the handle is
    r=wedge(ring,205,245); v['rare']=ramp(r,['253A5E','3C5E8B','4F8FBA'])
    # epic: deep violet and thicker, ONE full thin dry violet stroke inside (a reduced ring, three pixels thick, open at the handle)
    thick=ndi.binary_dilation(ring,iterations=2); e=wedge(thick,200,250); o=ramp(e,['241527','402751','7A367B'])
    small=np.array(Image.fromarray((ndi.binary_erosion(ring,iterations=5)*255).astype(np.uint8)).resize((int(g.shape[1]*0.70),int(g.shape[0]*0.70)),Image.NEAREST))>0
    inner=np.zeros(g.shape[:2],bool); h,w=small.shape; oy,ox=int(cy-h/2),int(cx-w/2); inner[oy:oy+h,ox:ox+w]=small
    inner=ndi.binary_closing(inner,iterations=1)&wedge(inner|True,200,250)&ndi.binary_dilation(inner,iterations=0) if False else wedge(ndi.binary_closing(inner,iterations=1),200,250)
    o[inner,:3]=H('7A367B')[:3]; o[inner,3]=255; v['epic']=o
    # legendary: black, with a few long broken gold-leaf streaks along the brush direction (arcs in a narrow radial band), matte
    l=wedge(ring,215,240); o=rgba(l,INK); rng=np.random.default_rng(11)
    for (a0,a1,fr,hw) in ((20,78,0.35,3.2),(62,118,0.68,3.0),(128,176,0.3,2.8),(252,306,0.62,3.2),(296,338,0.3,2.4)):
        t=np.clip((ang-a0)/(a1-a0),0,1); taper=np.sin(np.pi*t)**0.9               # thin, pointed at both ends
        rc=rmin+(rmax-rmin)*fr+2.0*np.sin(t*np.pi*2)                              # follows the stroke, a slight wobble
        band=(np.abs(rr_-rc)<=hw*taper)&(ang>=a0)&(ang<=a1)&l
        broken=band&(ndi.gaussian_filter(rng.normal(0,1,g.shape[:2]),(1,5))>-0.35)       # a little broken, like leaf caught on the stroke
        o[broken,:3]=np.where((rng.random(broken.sum())<0.6)[:,None],H('F2C14E')[:3],H('DE9E41')[:3]); o[broken,3]=255
    v['legendary']=o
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
    sp=Image.open('/tmp/it/assets/icons/items/sword_t2.png').convert('RGBA'); sp=sp.resize((sp.width*4,sp.height*4),Image.NEAREST)
    al=np.array(sp)[...,3]>0; halo=ndi.binary_dilation(al,iterations=3); hl=np.zeros(sp.size[::-1]+(4,),np.uint8); hl[halo]=VEL
    pos=(108-sp.width//2,148-sp.height//2); im.alpha_composite(Image.fromarray(hl),pos); im.alpha_composite(sp,pos)
    d=ImageDraw.Draw(im); M='assets/fonts/Spectral-Medium.ttf'; f=ImageFont.truetype(M,26); f22=ImageFont.truetype(M,22); f2=ImageFont.truetype(M,44); f3=ImageFont.truetype(M,21)
    ink=(43,35,32,255); mute=(85,76,72,255)
    def centred(t,y,font,fill,track=0):
        if track:
            w=sum(d.textlength(c,font=font)+track for c in t)-track; x=108-w/2
            for c in t: d.text((x,y),c,font=font,fill=fill,anchor='ls'); x+=d.textlength(c,font=font)+track
        else: d.text((108,y),t,font=font,fill=fill,anchor='ms')
    centred('ARME',41,f3,mute,2)
    if d.textlength(name,font=f)<=168: centred(name,278,f,ink)
    else: p=name.split(' '); k=len(p)//2 if len(p)>2 else 1; centred(' '.join(p[:k]),270,f22,ink); centred(' '.join(p[k:]),296,f22,ink)
    d.line((84,314,132,314),fill=(120,110,104,255),width=2); centred(num,350,f2,ink); centred('ATQ',369,f3,mute,1.5)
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
