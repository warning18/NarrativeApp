"""Unmade knight by hand (code), 0 gens: a longer, broader sword along each view's own sword line (64x64 canvas, figure at offset (8,10), feet row 56 like the slum thug), and the violet cracks rebuilt as a few clear lines with a light violet core and a darker violet edge. python3 art/pixellab-style-test/knight_fix.py"""
import numpy as np,colorsys,os
from PIL import Image
from scipy import ndimage as ndi
D8=['west','south','east','north','south-east','north-east','north-west','south-west']
OX,OY=8,10
H=lambda s:np.array([int(s[i:i+2],16) for i in (0,2,4)],np.uint8)
LIGHT,MID,SHADE,OUT=H('E9EDEA'),H('B8C2BF'),H('737F83'),H('090A14')
VCORE,VEDGE=H('D9B8FF'),H('7B3FA3')
def hsv(rgb):
    r,g,b=[rgb[...,i]/255. for i in range(3)];mx=np.maximum(np.maximum(r,g),b);mn=np.minimum(np.minimum(r,g),b);d=mx-mn+1e-9
    h=np.where(mx==r,((g-b)/d)%6,np.where(mx==g,(b-r)/d+2,(r-g)/d+4))*60;s=np.where(mx>0,d/(mx+1e-9),0);return h,s,mx
def cracks(a):
    """a: padded RGBA. Keep the clearest crack lines, light core + dark edge; drop the rest into the armour colour."""
    rgb=a[...,:3].astype(float);op=a[...,3]>0;h,s,v=hsv(rgb)
    vio=op&(h>=272)&(h<=322)&(s>0.38)&(v>0.20)&(v<0.70)
    lab,n=ndi.label(vio,structure=np.ones((3,3)));sz=ndi.sum(vio,lab,range(1,n+1))
    order=[i for i in np.argsort(-sz) if 3<=sz[i]<=40][:4]       # the four clearest crack marks stay
    keep=np.zeros_like(vio)
    for i in order:keep|=lab==(i+1)
    # stray dark purple specks (the model's stains) that are not the cape: take the colour of the armour around them
    dm=op&(h>=290)&(h<=352)&(s>0.22)&(v<0.5)&~keep&~vio
    lab2,n2=ndi.label(dm,structure=np.ones((3,3)));sz2=ndi.sum(dm,lab2,range(1,n2+1))
    small=np.zeros_like(dm)
    for i in range(n2):
        if sz2[i]<=5:small|=lab2==(i+1)
    vio=vio|small;keep=keep&~small
    out=a.copy()
    # the dropped marks take the colour of the armour around them
    drop=vio&~keep
    steel=op&~vio;idx=ndi.distance_transform_edt(~steel,return_distances=False,return_indices=True)
    for y,x in zip(*np.where(drop)):out[y,x,:3]=a[idx[0][y,x],idx[1][y,x],:3]
    # kept marks: thin to a line (the skeleton-ish core = pixels with a steel neighbour on both sides are edge)
    core=ndi.binary_erosion(keep,structure=np.ones((3,3)))|(keep&~ndi.binary_dilation(~keep&op&(a[...,:3].astype(int).sum(-1)>0)&~vio,iterations=0)&False)
    out[...,:3][keep]=VCORE
    edge=ndi.binary_dilation(keep,structure=[[0,1,0],[1,1,1],[0,1,0]])&~keep&op&((rgb.sum(-1)>120))
    out[...,:3][edge]=VEDGE
    return out
def sword(a,dn,tip_pad=1):
    op=a[...,3]>0;lum=a[...,:3].astype(int).sum(-1)
    m=op&(lum>=585);lab,n=ndi.label(m,structure=np.ones((3,3)));
    if n==0:return a
    sz=ndi.sum(m,lab,range(1,n+1));i=int(np.argmax(sz))+1
    if sz[i-1]<8:return a
    ys,xs=np.where(lab==i);P=np.stack([xs,ys],1).astype(float);c=P.mean(0);u,s_,vt=np.linalg.svd(P-c);d=vt[0]
    proj=(P-c)@d;a_end=c+d*proj.min();b_end=c+d*proj.max()
    body=np.array([32.,34.])                                     # the body centre of the padded figure
    near,far=(a_end,b_end) if np.linalg.norm(a_end-body)<np.linalg.norm(b_end-body) else (b_end,a_end)
    d=(far-near)/np.linalg.norm(far-near);hilt=near-d*1.5
    # length: as long as possible up to 34 px with the tip inside the canvas
    L=0
    for t in range(1,60):
        p=hilt+d*t
        if p[0]<1 or p[0]>62 or p[1]<1 or p[1]>62:break
        L=t
    L=min(L,31)
    out=a.copy();W=1.9;Y,X=np.mgrid[0:64,0:64];rel=np.stack([X,Y],-1).astype(float)-hilt
    t=rel@d;perp=rel[...,0]*(-d[1])+rel[...,1]*d[0]
    taper=np.clip((L-t)/5.0,0,1)*0.5+0.5                          # a pointed tip over the last 5 px
    inside=(t>=0)&(t<=L)&(np.abs(perp)<=W*taper)
    outline=(t>=-1)&(t<=L+1)&(np.abs(perp)<=W*taper+1.0)&~inside
    # light on the upper edge, shade on the lower one (light from the top left)
    up=perp if abs(d[0])>=abs(d[1]) else -perp
    out[...,:3][outline]=OUT;out[...,3][outline]=255
    col=np.where(up[...,None]<-0.6,LIGHT,np.where(up[...,None]<0.7,MID,SHADE)).astype(np.uint8)
    out[...,:3][inside]=col[inside];out[...,3][inside]=255
    # a crossguard where the hand holds it
    g=(np.abs(t-1.5)<=0.8)&(np.abs(perp)<=3.2);out[...,:3][g]=H('C9923E');out[...,3][g]=255
    return out
os.makedirs('art/proposals/foes-pro/knight',exist_ok=True)
tiles=[]
for dn in D8:
    im=np.array(Image.open(f'art/pixellab-style-test/raw/knight_pro/Idle/rotations/{dn}.png').convert('RGBA'));im[...,3]=np.where(im[...,3]>=128,255,0)
    pad=np.zeros((64,64,4),np.uint8);pad[OY:OY+48,OX:OX+48]=im
    a=sword(pad,dn);a=cracks(a)
    Image.fromarray(a).save(f'art/proposals/foes-pro/knight/unmade_knight_{dn}.png');tiles.append(Image.fromarray(a))
S=4;B=Image.new('RGBA',(8*(64*S+4),64*S),(45,55,50,255))
for i,t in enumerate(tiles):B.alpha_composite(t.resize((64*S,64*S),Image.NEAREST),(i*(64*S+4),0))
B.save('/tmp/knight_fix.png');print(B.size)
