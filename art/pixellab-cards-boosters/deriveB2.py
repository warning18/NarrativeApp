"""B packets v2: three clearly different materials (leather+iron, pale linen, dark red velvet) + a charcoal clan pack, a LIGHT stamped emblem on a darker pressed disc, cracked/open following the crimp. By code on the generated packs."""
import sys,math
sys.path.insert(0,'art/pixellab-packets'); sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import draw2 as D2
from packetB import emblem_art as _ea
Q=['.xxxx.','xx..xx','....xx','...xx.','..xx..','..xx..','......','..xx..']
def emblem_art(kind):
    if kind=='gamble': return np.kron(np.array([[c=='x' for c in r] for r in Q]),np.ones((2,2),int)).astype(bool)
    return _ea(kind)
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
INK=(9,10,20,255)
R='art/pixellab-cards-boosters/raw/'
SRC={'gear':R+'gearB_0_s1.png','supplies':R+'B_supplies_0_s1.png','purse':R+'B_purse_0_s1.png','crows':R+'B_crows_0_s1.png','gamble':R+'B_gamble_0_s1.png'}
TARGET={ # dark .. light body ramps
 'supplies':[H(c) for c in ['4D2B32','7A4841','AD7757','C09473','D7B594','E7D5B3','FFF6E0']],
 'purse':[H(c) for c in ['241527','411D31','602C2C','752438','A53030','A53030','CF573C']],
 'gamble':[H(c) for c in ['10141F','10141F','151D28','151D28','241527','241527','402751']],
 'crows':[H(c) for c in ['10141F','151D28','202E37','2A2342' if False else '402751','394A50','577277','819796']],
}
CORD={'gamble':H('A53030'),'gear':None,'supplies':H('468232'),'purse':H('C09473'),'crows':H('A8B5B2')}
DISC={'gamble':H('151D28'),'gear':H('4D2B32'),'supplies':H('602C2C'),'purse':H('411D31'),'crows':H('151D28')}
STAMP={'gamble':H('CF573C'),'gear':H('E7D5B3'),'supplies':H('FFF6E0'),'purse':H('E7D5B3'),'crows':H('C7CFCC')}
def lum(c): return 0.3*c[0]+0.59*c[1]+0.11*c[2]
def to46(a): return np.concatenate([np.zeros((a.shape[0],1,4),np.uint8),a[:,2:46],np.zeros((a.shape[0],1,4),np.uint8)],axis=1)
def recolour(a,kind):
    if kind=='gear': return a
    out=a.copy(); red=(a[...,0].astype(int)>a[...,1].astype(int)*1.5+10)&(a[...,3]>127) if kind=='gamble' else None
    body=[tuple(c) for c in np.unique(a[a[...,3]>127][:,:3],axis=0) if tuple(c)!=(9,10,20) and tuple(c)!=(16,20,31)]
    body.sort(key=lum); T=TARGET[kind]; n=len(body)
    lut={c:T[min(len(T)-1,int(round(i*(len(T)-1)/max(1,n-1))))] for i,c in enumerate(body)}
    for y in range(a.shape[0]):
        for x in range(46):
            if red is not None and red[y,x]: out[y,x,:3]=H('A53030') if lum(a[y,x,:3])<110 else H('CF573C'); continue
            if a[y,x,3]>127 and tuple(a[y,x,:3]) in lut: out[y,x,:3]=lut[tuple(a[y,x,:3])]
    return out
def disc_and_stamp(a,kind,cy=58,cx=23,rad=16,tall=0):
    out=a.copy(); h=out.shape[0]; cy+=tall
    rng=np.random.default_rng(3)
    for y in range(cy-rad,cy+rad+1):
        for x in range(cx-rad,cx+rad+1):
            d=math.hypot(x-cx,(y-cy)*1.04)
            if d<=rad-1 and 0<=y<h and out[y,x,3]:
                out[y,x,:3]=DISC[kind]
                if rng.random()<.07: out[y,x,:3]=[min(255,v+14) for v in DISC[kind]]
            elif rad-1<d<=rad and 0<=y<h and out[y,x,3]:
                out[y,x,:3]=H('090A14') if (x+y)%2 else DISC[kind]
    mk=emblem_art(kind)
    mh,mw=mk.shape
    if mh>2*rad-6 or mw>2*rad-4:
        k=max(mh/(2*rad-6),mw/(2*rad-4)); mk=np.array(Image.fromarray((mk*255).astype(np.uint8)).resize((int(mw/k),int(mh/k)),Image.NEAREST))>127; mh,mw=mk.shape
    y0=cy-mh//2; x0=cx-mw//2
    for y in range(mh):
        for x in range(mw):
            if mk[y,x]: out[y0+y,x0+x,:3]=STAMP[kind]; out[y0+y,x0+x,3]=255
    # a dark impression under the emblem's lower edge
    for y in range(mh):
        for x in range(mw):
            if mk[y,x] and (y+1>=mh or not mk[y+1,x]): out[y0+y+1,x0+x,:3]=H('090A14')
    return out
def closed(kind):
    a=to46(np.array(Image.open(SRC[kind]).convert('RGBA'))[4:92+ (6 if kind=='crows' else 0)]) if kind!='crows' else to46(np.array(Image.open(SRC[kind]).convert('RGBA'))[4:92])
    tall=0
    if kind=='crows':   # 88 -> 102: repeat a plain stretch under the belt band
        slab=a[30:30+14].copy(); a=np.concatenate([a[:30],slab,a[30:]],axis=0); tall=14
    if kind=='gear':
        anvil=(a[...,:3]==np.array(H('151D28'))).all(-1)&(a[...,3]>0); a[anvil,:3]=H('602C2C')
    a=recolour(a,kind)
    return disc_and_stamp(a,kind,tall=tall),tall
def cracked(a):
    a=a.copy(); h=a.shape[0]
    # the tear follows the crimp: a zig-zag through the pleats from the top to the cord, the cord cut and hanging
    x=23
    for y in range(1,22):
        x+= (1 if (y//3)%2 else -1)*(1 if y%3==0 else 0)
        a[y,x]=0; a[y,x+1]=INK; 
        if y>3: a[y,x-1]=INK
    for k in range(20):
        yy=40+k+(h-88)
        if 0<=yy<h: a[yy,22+int(2.5*math.sin(k*0.9))]=INK
    return a
def open_(kind,full,tall):
    h=full.shape[0]; H2=146+tall
    cut=24                       # keep the lower pleats, tear the top along them
    body=full[cut:]
    a=np.zeros((H2,46,4),np.uint8); a[H2-body.shape[0]:]=body; top=H2-body.shape[0]
    prof=[0,2,1,3,1,0,2,1,3,2]   # a torn edge that follows the pleats
    for x in range(1,45):
        y=top+prof[x%len(prof)]; a[top:y+1,x]=0
    # the crimp folded down as two flaps over the shoulders
    crimp=full[2:20]
    for side,(x0,x1) in enumerate(((1,17),(29,45))):
        for k in range(12):
            for w in range(x1-x0):
                src=crimp[(k*18)//12,x0+w]
                if src[3]:
                    yy=top+2+k//2+((w//5) if side==0 else ((x1-x0-1-w)//5))
                    if 0<=yy<H2: a[yy,x0+w]=src
    backs=np.array(D2.card_back2(22,34).convert('RGBA'))
    for (bx,by) in ((5,top-30),(19,top-38),(12,top-46)):
        for y in range(34):
            for x in range(22):
                if backs[y,x,3] and 0<=by+y<H2 and (not a[by+y,bx+x,3] or by+y<top+1): a[by+y,bx+x]=backs[y,x]
    al=a[...,3]>0; pad=np.pad(al,1); ring=np.zeros_like(pad)
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)): ring|=np.roll(np.roll(pad,dx,1),dy,0)
    ring&=~pad; ring=ring[1:-1,1:-1]; a[ring]=INK
    return a
if __name__=='__main__':
    import os; os.makedirs('art/pixellab-cards-boosters/packets/B2',exist_ok=True)
    Wd=Image.new('RGBA',(15*104,340),(52,60,76,255)); x=6
    for kind in ('gear','supplies','purse','crows','gamble'):
        c,tall=closed(kind)
        for st,a in (('closed',c),('cracked',cracked(c)),('open',open_(kind,c,tall))):
            im=Image.fromarray(a); im.save(f'art/pixellab-cards-boosters/packets/B2/packet_B_{kind}_{st}.png'); Wd.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,4)); x+=104
    Wd.convert('RGB').save('/tmp/pB3.png')
