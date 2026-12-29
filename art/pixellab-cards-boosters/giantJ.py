"""Blank Judge: body-only idles. Plate (window, wall, arch) is built still; only the body moves.
Whole-pixel steps, no blur, no scaling. 1x = 180x320 layer space; GIFs upscale 2x (page size)."""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
C='/tmp/fp/assets/visuals/colossus/'
def rgba(p): return np.array(Image.open(p).convert('RGBA'))
BASE=rgba(C+'judge_base.png'); HEAD=rgba(C+'judge_head.png')
STRIP=np.array(Image.open(C+'judge_chains_sway_4f.png').convert('RGBA'))
FR=[STRIP[:, i*180:(i+1)*180] for i in range(4)]
H,W=320,180
MASK_POLY=[(88,31),(96,31),(104,34),(109,40),(113,48),(117,58),(122,68),(126,76),(133,81),(141,85),(149,89),(150,92),(150,118),(158,122),(166,134),(168,150),(179,152),(179,319),(0,319),(0,125),(5,118),(10,108),(15,98),(22,90),(30,86),(42,82),(50,80),(54,72),(58,64),(62,56),(66,48),(72,41),(80,34)]
HEAD_POLY=[(88,31),(96,31),(104,34),(109,40),(113,48),(117,58),(122,68),(126,76),(130,84),(130,104),(52,104),(50,84),(54,72),(58,64),(62,56),(66,48),(72,41),(80,34)]
def poly(pts):
    im=Image.new('L',(W,H),0); ImageDraw.Draw(im).polygon(pts,fill=255); return np.array(im)>0
MASK=poly(MASK_POLY); HEADM=poly(HEAD_POLY)
MASK=ndi.binary_dilation(MASK,iterations=2)|MASK; HEADM=ndi.binary_dilation(HEADM,iterations=2)&MASK; HEADM[105:]=False
LEDGE_Y=262

# plate: the picture without the body, the body's edge repainted from the plate beside it (still)
def plate_of(frame_img):
    pl=frame_img.copy()
    hole=MASK.copy(); hole[160:]=False          # below 160 no plate shows: keep the picture
    idx=ndi.distance_transform_edt(hole,return_distances=False,return_indices=True)
    ys,xs=idx
    pl[hole]=frame_img[ys[hole],xs[hole]]
    return pl
def frame_with_chains(fi):
    """base with the chain strip frame fi, only where the body is (plate chains stay at frame 0)"""
    im=BASE.copy()
    op=FR[fi][...,3]>0
    use=op&MASK; use[LEDGE_Y:]=False
    im[use]=FR[fi][use]
    return im
PLATE=plate_of(BASE)
# row bands of the torso, boundaries snapped to the calmest rows
def calm_row(lo,hi):
    best=None
    for y in range(lo,hi):
        d=(BASE[y,:,:3].astype(int)-BASE[y-1,:,:3]).__abs__().sum()
        if best is None or d<best[0]: best=(d,y)
    return best[1]
BOUNDS=[calm_row(125,140),calm_row(170,185),calm_row(205,220),calm_row(235,250)]
def weight(y):
    if y>=LEDGE_Y: return 0.0
    ws=[1.0]+[.75,.5,.25,.1]
    k=sum(y>=b for b in BOUNDS)
    return ws[k]
def shifted(img,alpha,dyf,dxf,rows):
    """rigid-band shift of img rows: out[y]=img[y-dy(y)] with dx; returns rgba with alpha"""
    out=np.zeros((H,W,4),np.uint8)
    for y in range(H):
        dy=dyf(y); dx=dxf(y); sy=y-dy
        if sy<0 or sy>=H or y not in rows: continue
        row=img[sy].copy(); a=alpha[sy].copy()
        if dx:
            row=np.roll(row,dx,axis=0); a=np.roll(a,dx)
            if dx>0: a[:dx]=False
            else: a[dx:]=False
        out[y,:,:]=row; out[y,:,3]=np.where(a,255,0)
    return out
def over(dst,src):
    a=src[...,3:4]>0
    return np.where(a,src,dst)
# the torso keeps the body under the head clean: rows 96..106 inside the head take the cloth of row 108
def torso_source(fi):
    im=frame_with_chains(fi).copy()
    for y in range(96,107):
        m=HEADM[y]
        im[y][m]=im[108][m]
    return im
def render(p_params,fi=0):
    """p_params: dict(ty=amp of torso dy (float, rows <=125 full), tx=dx amp whole px, hy,hx head dy/dx, hdx_top tilt,
    cens: censer swing px, hand: hand lift px)"""
    ty=p_params.get('ty',0);tx=p_params.get('tx',0);hy=p_params.get('hy',0);hx=p_params.get('hx',0)
    tilt=p_params.get('tilt',0);cens=p_params.get('cens',0);hand=p_params.get('hand',0)
    src=torso_source(fi)
    out=PLATE.copy()
    # rows >=160 of the plate are the picture itself
    dyf=lambda y:int(np.floor(ty*weight(y)+.5))
    dxf=lambda y:int(np.floor(tx*weight(y)+.5))
    tor=shifted(src,MASK,dyf,dxf,range(H))
    # fill rows opened between bands by the shifted picture itself (out = still picture below 160)
    out=over(out,tor)
    # censer swing: rows 127..157, x 106..127 move sideways in steps (the brass pot more than its string)
    if cens:
        x0,x1=106,124
        for y in range(127,158):
            dx=int(np.floor(cens*(y-127)/30+.5))
            if dx==0: continue
            seg=out[y,x0:x1].copy(); bgc=out[y,x0-2].copy()
            out[y,x0:x1]=bgc
            lo=max(x0,x0+dx); hi=min(x1,x1+dx)
            out[y,lo:hi]=seg[lo-x0-dx:hi-x0-dx]
    # head piece
    hdy=int(np.floor(hy+.5)); hdx=int(np.floor(hx+.5))
    dyh=lambda y:hdy
    def dxh(y):
        return hdx+int(np.floor(tilt*(104-y)/70+.5)) if tilt else hdx
    hd=shifted(frame_with_chains(fi),HEADM,dyh,dxh,range(H))
    out=over(out,hd)
    return out

def sm(t): return .5-.5*np.cos(2*np.pi*(t%1))      # 0..1..0
def bump(p,a,b):                                       # 0..1..0 smooth bump between a and b
    if p<a or p>b: return 0.0
    return .5-.5*np.cos(2*np.pi*(p-a)/(b-a))
def idleA(p): return dict(ty=3*sm(p),hy=4*sm(p-.1))
def idleB(p):
    s=np.sin(2*np.pi*p); return dict(tx=2*s,ty=1.0*(1-np.cos(4*np.pi*p))/2,hx=-1.5*np.sin(2*np.pi*(p-.12)))
def idleC(p): return dict(ty=-2*sm(p),hy=-2*sm(p-.14))
def idleD(p):
    return dict(ty=-1*sm(p*2),hy=-1*sm(p*2-.12),tilt=-2.2*bump(p,.1,.4),
                cens=3.4*bump(p,.55,.95)*np.sin(2*np.pi*(p-.55)*3))
IDLES={'A_lean':(idleA,8.0),'B_sway':(idleB,8.0),'C_breath':(idleC,6.8),'D_gesture':(idleD,14.0)}
def chain_frame(t): return int(t/0.8)%4
def today(t):
    b=sm(t/6.8*.5) if False else (.5-.5*np.cos(2*np.pi*(t/6.8)))   # reverse-repeat 0..1..0 over 6.8 s each way -> period 13.6
    b=abs(((t/6.8)%2)-1)                                          # 0..1..0 triangle ease
    b=.5-.5*np.cos(np.pi*((t/6.8)%2 if (t/6.8)%2<1 else 2-(t/6.8)%2))
    fi=int(t/(16/48))%4
    im=BASE.copy(); op=FR[fi][...,3]>0; im[op]=FR[fi][op]
    big=np.kron(im,np.ones((2,2,1),np.uint8))
    hd=np.kron(HEAD,np.ones((2,2,1),np.uint8))
    s=int(round(b))
    sh=np.zeros_like(hd); 
    if s: sh[:-s]=hd[s:]
    else: sh=hd
    # head layer is shifted up by s (2x px)
    a=sh[...,3:4].astype(float)/255
    big=(big*(1-a)+sh*a).astype(np.uint8)
    return big
def new2x(fn,t,period):
    p=(t/period)%1
    return np.kron(render(fn(p),chain_frame(t)),np.ones((2,2,1),np.uint8))
