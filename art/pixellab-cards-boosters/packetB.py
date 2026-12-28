"""Packet direction B: a medieval card pack, cloth or leather wrap, stitched edge, crimped/gathered top bound with twine, one big stamped emblem; tears/unties open.
46 wide; closed 46x88 (clan 46x102), cracked same, open 46x146 (clan 46x160) with the real card backs rising. By code (Apollo). python3 packetB.py"""
import sys,random,math
sys.path.insert(0,'art/pixellab-packets')
import numpy as np
from PIL import Image
import draw2 as D2
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14')
RAMP={ # dark .. light
 'gear':[H('341C27'),H('4D2B32'),H('7A4841'),H('AD7757'),H('C09473')],
 'supplies':[H('7A4841'),H('AD7757'),H('C09473'),H('D7B594'),H('E7D5B3')],
 'crows':[H('1E1D39'),H('402751'),H('5B2F66') if False else H('7A367B'),H('A23E8C'),H('C65197')],
}
TWINE={'gear':(H('AD7757'),H('D7B594'),H('E7D5B3')),'supplies':(H('468232'),H('75A743'),H('A8CA58')),'crows':(H('819796'),H('A8B5B2'),H('EBEDE9'))}
STAMP={'gear':H('151D28'),'supplies':H('25562E'),'crows':H('1E1D39')}
EMB={'gear':'gear','supplies':'supplies','crows':'crows'}
Wd=46
def C(w,h): return np.zeros((h,w,4),np.uint8)
def sprite(rows,pal):
    h=len(rows); w=max(len(r) for r in rows); a=np.zeros((h,w,4),np.uint8)
    for y,r in enumerate(rows):
        for x,ch in enumerate(r):
            if ch in pal: a[y,x]=pal[ch]
    return a
def blit(dst,src,x,y):
    h,w=src.shape[:2]
    for yy in range(h):
        for xx in range(w):
            if src[yy,xx,3] and 0<=y+yy<dst.shape[0] and 0<=x+xx<dst.shape[1]: dst[y+yy,x+xx]=src[yy,xx]
def emblem_art(kind):
    """the stamp: the emblem bitmap doubled, as a 1-bit mask"""
    if kind in ('crows','mire','dominion','vigil','compact','penitents'): im=D2.clan_emblem(kind,18)
    else: im=D2.emb2(kind)
    a=np.array(im.convert('RGBA')); m=(a[...,3]>0)&(a[...,:3].sum(-1)<200)
    ys,xs=np.where(m); m=m[ys.min():ys.max()+1,xs.min():xs.max()+1]
    return np.kron(m.astype(np.uint8),np.ones((2,2),np.uint8)).astype(bool)
def body(kind,h,tear=0,seed=5):
    """the pack's body, width 46, height h; tear 0 closed, 1 cracked, 2 open mouth"""
    r=random.Random(seed); R=RAMP[kind]; a=C(Wd,h)
    top=12 if tear<2 else 8
    for y in range(top,h-1):
        t=(y-top)/(h-1-top); bulge=int(round(1.5*math.sin(math.pi*min(1,t*1.1)))); taper=int(max(0,(t-0.9)*14))
        x0=1-0+max(0,2-bulge)+taper; x1=Wd-2-max(0,2-bulge)-taper
        for x in range(x0,x1+1):
            e=min(x-x0,x1-x,y-top,h-2-y)
            c=R[3]
            if x-x0<=2: c=R[4]
            elif x1-x<=3: c=R[2]
            if x1-x<=1: c=R[1]
            if y>=h-5: c=R[1] if x1-x<=6 else R[2]
            # weave / grain
            if kind=='supplies' and (x+y)%4==0 and 3<x-x0<x1-x-3: c=R[2] if c==R[3] else c
            if kind=='gear' and (x*3+y)%11==0 and r.random()<.5: c=R[2]
            if kind=='crows' and (x+2*y)%5==0 and r.random()<.35: c=R[4] if c==R[3] else c
            if e<=1 and r.random()<.5: c=R[1]
            a[y,x]=c
        a[y,x0]=INK; a[y,x1]=INK
    for x in range(1,Wd-1):
        if a[top,x,3]: a[top,x]=INK
        if a[h-2,x,3]: a[h-2,x]=INK
    # stitched edge: dashes 3 px inside the side edges
    sc=TWINE[kind][1]
    for y in range(top+8,h-5,4):
        for yy in (y,y+1):
            xa=[x for x in range(Wd) if a[yy,x,3]]
            if xa: a[yy,min(xa)+3]=sc; a[yy,max(xa)-3]=sc
    # patches and a crease
    for (cx,cy,w,hh) in ((9,h-20,7,6),(Wd-14,top+30,6,6)):
        if cy<h-6:
            a[cy:cy+hh,cx:cx+w]=R[2]; a[cy,cx:cx+w]=INK; a[cy+hh-1,cx:cx+w]=INK; a[cy:cy+hh,cx]=INK; a[cy:cy+hh,cx+w-1]=INK
            for k in range(0,w,2): a[cy+1,cx+k]=TWINE[kind][1]; a[cy+hh-2,cx+k]=TWINE[kind][1]
    return a,top
def crimp(a,kind,top,open_=False):
    """the gathered top: pleats pinched in a row, a scalloped upper edge, bound with twine; cracked/open tears it"""
    R=RAMP[kind]; tw=TWINE[kind]; pl=[R[4],R[3],R[1],R[2]]
    y0=2
    for x in range(4,Wd-4):
        k=(x-4)%4
        edge=y0+(0 if k in(1,2) else 2)+(1 if (x//4)%2 else 0)
        for y in range(edge,top+1):
            a[y,x]=pl[k] if y>=edge+1 else INK
    # taper the crimp to the pinch at the neck (twine) and flare at the base
    for y in range(y0+3,top-4):
        t=(y-y0)/(top-y0); ins=int(round((1-t)*0))
    # twine wrap
    for y in range(top-6,top-1):
        for x in range(4,Wd-4):
            c=tw[1] if y in (top-5,top-3) else tw[0]
            a[y,x]=c if (x+y)%5 else tw[2]
        a[y,3]=INK; a[y,Wd-4]=INK
    a[top-7,4:Wd-4]=INK; a[top-1,4:Wd-4]=INK
    # a knot and two tails at the right
    kx=Wd-12
    a[top-8:top+1,kx:kx+5]=tw[1]; a[top-8,kx:kx+5]=INK; a[top,kx:kx+5]=INK; a[top-8:top+1,kx]=INK; a[top-8:top+1,kx+4]=INK; a[top-5:top-2,kx+2]=tw[2]
    for k in range(10):
        a[top+1+k,kx+1+k//4]=tw[0]; a[top+1+k,kx+2+k//4]=tw[1]; a[top+1+k,kx+3+k//4]=INK if k>8 else tw[0]
        a[top+1+k,kx-3-k//5]=tw[0]; a[top+1+k,kx-2-k//5]=tw[1]
def stamp(a,kind,top,cracked=False):
    m=emblem_art(kind); mh,mw=m.shape; R=RAMP[kind]; col=STAMP[kind]
    cx=(Wd-mw)//2; cy=top+ (a.shape[0]-top-mh)//2+2
    # a pressed plate behind the emblem: a darker disc with a lit lip
    rr=max(mw,mh)//2+4; pcx,pcy=cx+mw//2,cy+mh//2
    for y in range(pcy-rr,pcy+rr+1):
        for x in range(pcx-rr,pcx+rr+1):
            d=math.hypot(x-pcx,(y-pcy)*1.05)
            if d<=rr and a[y,x,3]:
                a[y,x]=R[1] if d<rr-1.5 else (R[4] if x+y<pcx+pcy else R[1])
    for y in range(mh):
        for x in range(mw):
            if m[y,x]:
                a[cy+y,cx+x]=col
                if y>0 and not m[y-1,x]: pass
    # a lit lower-right edge on the stamp (an impression)
    for y in range(mh):
        for x in range(mw):
            if m[y,x] and (y+1>=mh or not m[y+1,x]) and a[cy+y+1,cx+x,3] and tuple(a[cy+y+1,cx+x])!=tuple(col): a[cy+y+1,cx+x]=R[4]
    if cracked:
        for k in range(mh+6): a[cy-3+k,cx+mw//2-3+int(2*math.sin(k/2))]=INK
def outline_all(a):
    al=a[...,3]>0; pad=np.pad(al,1); ring=np.zeros_like(pad)
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)): ring|=np.roll(np.roll(pad,dx,1),dy,0)
    ring&=~pad; ring=ring[1:-1,1:-1]; a[ring]=INK
def make(kind,state):
    clan=(kind=='crows'); h=102 if clan else 88
    if state=='open': h=160 if clan else 146
    a,top=body(kind,h-0 if state!='open' else h-0)
    if state in('closed','cracked'):
        crimp(a,kind,top)
        stamp(a,kind,top,cracked=(state=='cracked'))
        if state=='cracked':
            # the crimp is split: a jagged tear down the pleats, the twine cut and hanging
            tw=TWINE[kind]; R=RAMP[kind]
            for y in range(2,top+4):
                x=Wd//2-6+int(2*math.sin(y*0.9))
                a[y,x]=INK; a[y,x+1]=R[0]
            a[top-6:top-1,Wd//2-4:Wd//2+2]=0; 
            for k in range(8): a[top-4+k,Wd//2-4-k//3]=tw[0]; a[top-4+k,Wd//2+2+k//3]=tw[0]
    else:
        # open: the mouth torn wide, the card backs rising out of it
        R=RAMP[kind]; tw=TWINE[kind]
        mouth_y=top
        for y in range(0,mouth_y+3): a[y,:]=0
        backs=[np.array(D2.card_back2(22,34).convert('RGBA')) for _ in range(3)]
        for i,(bx,by) in enumerate(((6,6),(24,3),(15,0))):
            blit(a,backs[i],bx+0,by+4+ (0 if i<2 else -2))
        # the torn flaps folded down over the mouth, left and right
        for side in (-1,1):
            for k in range(14):
                for w in range(8-k//3):
                    x=(7 if side<0 else Wd-8)+side*(-w if side>0 else w)*(-1 if side<0 else 1)
                    y=mouth_y-2+k//2+w//3
                    if 0<=x<Wd and 0<=y<a.shape[0]: a[y,x]=R[3] if w>1 else R[4]
        for x in range(2,Wd-2):
            if a[mouth_y+3,x,3]: a[mouth_y+3,x]=INK
        # twine hanging loose from the right flap
        for k in range(12): a[mouth_y+k,Wd-9+k//4]=tw[1]; a[mouth_y+k,Wd-8+k//4]=tw[0]
        stamp(a,kind,mouth_y+6,cracked=True)
    outline_all(a)
    return Image.fromarray(a)
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/packets/B',exist_ok=True)
    W=Image.new('RGBA',(9*104,330),(52,60,76,255)); x=6
    for kind in ('gear','supplies','crows'):
        for st in ('closed','cracked','open'):
            im=make(kind,st); im.save(f'art/pixellab-cards-boosters/packets/B/packet_B_{kind}_{st}.png'); W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,4)); x+=104
    W.convert('RGB').save('/tmp/pB.png')
