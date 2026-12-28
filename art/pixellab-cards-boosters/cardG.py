"""Card directions, corrected by hand from the PixelLab drawings: items sit in places that belong to the card (niche in planks, vellum, hollow in stone); B cut to transparent with side and bottom ornament; A with a plain nailed board; C two redraws. python3 cardG.py"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
R='art/pixellab-cards-boosters/rawC/'; O='art/handoff/card-directions/'
pal=np.unique(np.array(Image.open('art/pixellab-stats/apollo_forced.png').convert('RGB')).reshape(-1,3),axis=0).astype(int)
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
def snap(rgb):
    d=((rgb.astype(int)[:,None,:]-pal[None])**2).sum(2); return pal[d.argmin(1)].astype(np.uint8)
def shade(a,mask,f):
    ys,xs=np.where(mask); c=a[ys,xs,:3].astype(float)*f; a[ys,xs,:3]=snap(np.clip(c,0,255))
def niche(a,x0,y0,x1,y1):
    m=np.zeros(a.shape[:2],bool); m[y0:y1,x0:x1]=True
    shade(a,m,0.66)
    yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
    sh=m&((yy<y0+5)|(xx<x0+5)); shade(a,sh,0.6)           # light falls from the top left: the top and left walls are in shadow
    lip=(~m)&ndi.binary_dilation(m,iterations=3)&((yy>=y1-1)|(xx>=x1-1)); shade(a,lip,1.35)
    ring=ndi.binary_dilation(m,iterations=1)&~m; a[ring]=H('090A14')
    return a
def A():
    a=np.array(Image.open(R+'E_A_1_s2.png').convert('RGBA'))
    a=niche(a,22,26,194,246)
    # a plain nailed board for the name and number, made of PixelLab's own light plank tiled five times
    x0,y0,x1,y1=22,256,194,380
    src=np.array(Image.open(R+'E_A_1_s2.png').convert('RGBA'))[60:184,144:178].copy()
    for k in range(5):
        xs=x0+k*34; w=min(34,x1-xs); a[y0:y1,xs:xs+w]=src[:,:w]
        a[y0:y1,xs]=H('090A14')
    a[y0-1,x0-1:x1+1]=H('090A14'); a[y1,x0-1:x1+1]=H('090A14'); a[y0-1:y1+1,x0-1]=H('090A14'); a[y0-1:y1+1,x1]=H('090A14')
    for (nx,ny) in ((x0+8,y0+8),(x1-9,y0+8),(x0+8,y1-9),(x1-9,y1-9)):
        a[ny-2:ny+3,nx-2:nx+3]=H('090A14'); a[ny-1:ny+2,nx-1:nx+2]=H('577277'); a[ny-1,nx-1]=H('C7CFCC')
    return a
def D():
    a=np.array(Image.open(R+'E_D_1_s2.png').convert('RGBA')); return niche(a,26,28,190,248)
def B():
    a=np.array(Image.open(R+'E_B_0_s1.png').convert('RGBA')); h,w=a.shape[:2]
    yy,xx=np.mgrid[0:h,0:w]; band=(xx<12)|(xx>=w-12)|(yy<12)|(yy>=h-12); a[band,3]=0
    # a straight rounded outer edge with an ink line
    ins=~band; edge=ins&~ndi.binary_erosion(ins,iterations=1); a[edge]=H('090A14')
    # side ornament: the swirl and its tail copied (flipped) down the middle, feathered so the tone matches the page above and below
    for (xa,xb) in ((12,76),(w-76,w-12)):
        y0,y1=176,290; strip=a[70:70+(y1-y0)].copy()[::-1]
        orig=a[y0:y1,xa:xb].copy().astype(float); new=strip[:,xa-xa:xb-xa] if False else a[70:70+(y1-y0),xa:xb].copy()[::-1].astype(float)
        wgt=np.ones(y1-y0); ramp=np.linspace(0,1,24); wgt[:24]=ramp; wgt[-24:]=ramp[::-1]
        mix=orig*(1-wgt[:,None,None])+new*wgt[:,None,None]
        out=mix[...,:3].reshape(-1,3); out=snap(out).reshape(y1-y0,xb-xa,3)
        a[y0:y1,xa:xb,:3]=out
    return a
def C():
    a=np.array(Image.open(R+'E_C2_1_s4.png').convert('RGBA'))
    wool=a[200,60].copy(); hole=(a[...,3]==0)&(np.arange(a.shape[1])[None,:]>40)&(np.arange(a.shape[1])[None,:]<200)&(np.arange(a.shape[0])[:,None]>24)&(np.arange(a.shape[0])[:,None]<376)
    a[hole]=wool; return a
if __name__=='__main__':
    out={'A':A(),'B':B(),'C':C(),'D':D()}
    out['C1']=np.array(Image.open(R+'E_C2_0_s3.png').convert('RGBA'))
    for k,a in out.items(): Image.fromarray(a).save(O+f'direction_{k}_216x400_v2.png')
    bd=Image.new('RGBA',(5*440,820),(52,60,76,255))
    for i,k in enumerate(['A','B','C','C1','D']): bd.alpha_composite(Image.fromarray(out[k]).resize((432,800),Image.NEAREST),(i*440+4,4))
    bd.convert('RGB').save('docs/art/boards/card-directions-v2.png')
