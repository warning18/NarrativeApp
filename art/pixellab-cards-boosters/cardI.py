"""Manuscript card family v2 by hand: per-rarity frame and ornament colours (gold only for the legendary), shapes that grow (small corners, larger corners, side vines, full border and a crown on the top edge), clean vellum. python3 cardI.py"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
R='art/pixellab-cards-boosters/rawC/'; O='art/handoff/card-manuscript/'
INK=H('090A14')
pal=np.unique(np.array(Image.open('art/pixellab-stats/apollo_forced.png').convert('RGB')).reshape(-1,3),axis=0).astype(int)
def snap(rgb):
    d=((rgb.astype(int)[:,None,:]-pal[None])**2).sum(2); return pal[d.argmin(1)].astype(np.uint8)
def lum(a): return 0.3*a[...,0]+0.59*a[...,1]+0.11*a[...,2]
def ramp_map(a,mask,ramp,lo=40,hi=215):
    ys,xs=np.where(mask); l=lum(a[ys,xs]); r=np.array([H(c)[:3] for c in ramp])
    idx=np.clip(((l-lo)/(hi-lo)*len(ramp)).astype(int),0,len(ramp)-1); a[ys,xs,:3]=r[idx]
RING=lambda a:(lambda yy,xx:(xx<24)|(xx>=a.shape[1]-24)|(yy<24)|(yy>=a.shape[0]-24))(*np.mgrid[0:a.shape[0],0:a.shape[1]])
def clean(a,x0,x1,y0,y1,r=6):
    h,w=a.shape[:2]; yy,xx=np.mgrid[0:h,0:w]
    ins=(xx>=x0)&(xx<x1)&(yy>=y0)&(yy<y1)
    for cx,cy in ((x0+r,y0+r),(x1-r-1,y0+r),(x0+r,y1-r-1),(x1-r-1,y1-r-1)):
        zone=((xx<x0+r)&(xx<cx)|(xx>x1-r-1)&(xx>cx))&((yy<y0+r)&(yy<cy)|(yy>y1-r-1)&(yy>cy))
        ins&=~(zone&(((xx-cx)**2+(yy-cy)**2)>r*r))
    a[~ins]=0; edge=ins&~ndi.binary_erosion(ins,iterations=1); a[edge]=INK; return a
def orn_mask(a,x0,x1,y0,y1):
    rgb=a[...,:3].astype(int); sat=rgb.max(2)-rgb.min(2)
    yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
    inner=(xx>=x0+22)&(xx<x1-22)&(yy>=y0+22)&(yy<y1-22)
    return inner&(sat>85)&(a[...,3]>0)
def vellum_clean(a,x0,x1,y0,y1):
    rgb=a[...,:3].astype(int); inner=np.zeros(a.shape[:2],bool); inner[y0+24:y1-24,x0+24:x1-24]=True
    green=inner&(rgb[...,1]>rgb[...,0]+3)&(rgb.sum(2)>560); a[green,:3]=H('FFF6E0')[:3]
    return a
def side_vines(a,x0,x1,col):
    # the top swirl with its tail copied down both sides, feathered
    h,w=a.shape[:2]
    for (xa,xb) in ((x0,x0+70),(x1-70,x1)):
        for (y0,y1,flip) in ((176,290,True),):
            strip=a[70:70+(y1-y0),xa:xb].copy().astype(float)
            if flip: strip=strip[::-1]
            orig=a[y0:y1,xa:xb].copy().astype(float); n=y1-y0; wgt=np.ones(n); ramp=np.linspace(0,1,28); wgt[:28]=ramp; wgt[-28:]=ramp[::-1]
            mix=orig*(1-wgt[:,None,None])+strip*wgt[:,None,None]
            a[y0:y1,xa:xb,:3]=snap(mix[...,:3].reshape(-1,3)).reshape(n,xb-xa,3)
    return a
def crown(a,cx,y0):
    # a crown 47 px wide standing on the top edge, attached to the frame: gold, five points, jewels
    Y,y,c,r=H('F2C14E'),H('DE9E41'),H('FFF6E0'),H('A53030')
    W=47; rows=19
    for j in range(rows):
        for i in range(W):
            x=cx-W//2+i; yy=y0+j
            pts=[4,13,23,33,42]
            tip=min(abs(i-p) for p in pts)
            top=rows-9-max(0,5-tip)*1 if j<rows-5 else None
            body=(j>=rows-9 and True) or (j>=rows-9-max(0,6-tip)*1)
            inside=(j>=rows-9-(6-min(6,tip))) and not (j<rows-9 and tip>1)
            if inside: a[yy,x]=Y if (i+j)%7 else y
    a[y0+rows-6:y0+rows,cx-W//2:cx-W//2+W]=Y; a[y0+rows-3:y0+rows,cx-W//2:cx-W//2+W]=y
    for p in (4,13,23,33,42): a[y0+1:y0+3,cx-W//2+p-1:cx-W//2+p+2]=c
    for p in (13,23,33): a[y0+rows-5:y0+rows-3,cx-W//2+p-1:cx-W//2+p+2]=r
    m=(a[y0:y0+rows,cx-W//2-1:cx-W//2+W+1,3]>0)
    full=np.zeros(a.shape[:2],bool); full[y0:y0+rows,cx-W//2-1:cx-W//2+W+1]=m
    edge=ndi.binary_dilation(full,iterations=1)&~full&(a[...,3]==0); a[edge]=INK
    return a
FR={'common':['4D2B32','7A4841','AD7757','C09473'],'rare':['202E37','3C5E8B','4F8FBA','73BED3'],'epic':['241527','402751','7A367B','A23E8C'],'legendary':['884B2B','BE772B','DE9E41','F2C14E','E8C170']}
OR={'common':['4D2B32','7A4841','AD7757','C09473'],'rare':['202E37','3C5E8B','4F8FBA','73BED3'],'epic':['241527','402751','7A367B','A23E8C'],'legendary':['884B2B','BE772B','DE9E41','F2C14E','E8C170']}
def build(tier):
    if tier=='common':
        a=np.array(Image.open(R+'E_B_0_s1.png').convert('RGBA')); X0,X1,Y0,Y1=7,209,7,393
    else:
        a=np.array(Image.open(R+f'F_{tier}_0_s1.png').convert('RGBA')); X0,X1,Y0,Y1=8,208,10,391
    a=clean(a,X0,X1,Y0,Y1)
    ring=RING(a)&(a[...,3]>0)
    # the frame in the tier's own colours (gold only for the legendary)
    fr_mask=ring&(np.abs(a[...,:3].astype(int)-INK[:3]).sum(2)>40)
    ramp_map(a,fr_mask,FR[tier],lo=60,hi=215)
    om=orn_mask(a,X0,X1,Y0,Y1); ramp_map(a,om,OR[tier],lo=60,hi=215)
    a=vellum_clean(a,X0,X1,Y0,Y1)
    if tier=='epic': a=side_vines(a,X0,X1,None)
    if tier=='legendary':
        a=side_vines(a,X0,X1,None)
        # a wide gold-leaf frame: a gold band inside the ring
        yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
        band=(((xx>=X0+22)&(xx<X0+28))|((xx>=X1-28)&(xx<X1-22))|((yy>=Y0+22)&(yy<Y0+28))|((yy>=Y1-28)&(yy<Y1-22)))&(xx>=X0+22)&(xx<X1-22)&(yy>=Y0+22)&(yy<Y1-22)
        a[band]=H('F2C14E')
        inner=(xx>=X0+22)&(xx<X1-22)&(yy>=Y0+22)&(yy<Y1-22)
        a[ndi.binary_dilation(band,iterations=1)&~band&inner]=INK
        a[band&(((xx+yy)%5)==0)]=H('DE9E41')
        a=crown(a,108,0)
    return a
if __name__=='__main__':
    import os; os.makedirs(O,exist_ok=True)
    out={t:build(t) for t in ('common','rare','epic','legendary')}
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_{k}_216x400_v2.png')
    B=Image.new('RGBA',(4*440,820),(52,60,76,255))
    for i,k in enumerate(out): B.alpha_composite(Image.fromarray(out[k]).resize((432,800),Image.NEAREST),(i*440+4,4))
    B.convert('RGB').save('docs/art/boards/card-manuscript-family-v2.png')
