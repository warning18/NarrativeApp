import sys,os,json
sys.path.insert(0,'tool');sys.path.insert(0,'art/pixellab-faces')
import numpy as np
from PIL import Image,ImageDraw
from collections import Counter
from apollo_remap import remap
PICK={'warrior_troll_rite':2,'warrior_goblin_hammer':1,'warrior_naga_wave':1,'warrior_human_vow':3,'warrior_voidkin_blow':3,
'ranger_troll_volley':2,'ranger_goblin_arrows':1,'ranger_naga_roots':2,'ranger_human_mark':1,'ranger_voidkin_shot':1,
'rogue_troll_faces':1,'rogue_goblin_stink':1,'rogue_naga_quicksand':2,'rogue_human_untouched':1,'rogue_voidkin_memory':1,
'cleric_troll_song':1,'cleric_goblin_machine':1,'cleric_naga_balm':3,'cleric_human_protect':3,'cleric_voidkin_wound':2,
'mage_troll_rite':1,'mage_goblin_spark':1,'mage_naga_tide':1,'mage_human_speak':1,'mage_voidkin_ink':2}
def load64(i):
    im=Image.open(f'art/pixellab-faces/raw/{i}_{PICK[i]}.png').convert('RGBA');a=np.array(im);a[...,3]=np.where(a[...,3]>127,255,0)
    im=remap(Image.fromarray(a));b=np.array(im);b[...,3]=np.where(b[...,3]>127,255,0);return Image.fromarray(b)
def bbox_crop(im): return im.crop(im.getbbox())
def resample(im,w,h):
    """majority-colour resampling from any size to (w,h), hard pixels"""
    a=np.array(im.convert('RGBA'));H,W=a.shape[:2];o=np.zeros((h,w,4),np.uint8)
    for y in range(h):
        for x in range(w):
            y0,y1=int(y*H/h),max(int(y*H/h)+1,int(round((y+1)*H/h)));x0,x1=int(x*W/w),max(int(x*W/w)+1,int(round((x+1)*W/w)))
            blk=a[y0:y1,x0:x1].reshape(-1,4);op=blk[blk[:,3]>127]
            if len(op)*(3 if max(w,h)<=16 else 2)<len(blk): continue
            # outline wins when it is at least a third of the block, else the most common colour
            dark=[tuple(int(v) for v in p[:3]) for p in op if sum(int(v) for v in p[:3])<130]
            if len(dark)*2>=len(op) and dark: c=Counter(dark).most_common(1)[0][0]
            else: c=Counter(map(tuple,op[:,:3])).most_common(1)[0][0]
            o[y,x]=(*c,255)
    return Image.fromarray(o)
def fit(im,size,content):
    """crop to the subject, resample so its larger side is `content` px, centre on a size x size canvas"""
    c=bbox_crop(im);s=content/max(c.size);w,h=max(1,round(c.width*s)),max(1,round(c.height*s))
    r=resample(c,w,h);out=Image.new('RGBA',(size,size),(0,0,0,0));out.paste(r,((size-w)//2,(size-h)//2),r);return out

HEXV=['402751','7A367B','A23E8C','C65197','DF84A5']
def hx(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))
NAGA_PAL=np.array([hx(h) for h in '172038 253A5E 19332D 25562E 468232 73BED3 A4DDDB EBEDE9 C7CFCC 819796 090A14 F2C14E FFF6E0'.split()],float)
def load64(i):
    im=Image.open(f'art/pixellab-faces/raw/{i}_{PICK[i]}.png').convert('RGBA');a=np.array(im);a[...,3]=np.where(a[...,3]>127,255,0)
    raw=a.copy()
    if '_naga_' in i:
        from apollo_remap import _dist
        px=a[...,:3].reshape(-1,3).astype(float);d=_dist(px,NAGA_PAL);a[...,:3]=NAGA_PAL[d.argmin(1)].reshape(a.shape[:2]+(3,)).astype(np.uint8)
    else:
        b=np.array(remap(Image.fromarray(a)));a[...,:3]=b[...,:3]
    if '_voidkin_' in i:
        r,g,bb=[raw[...,k].astype(int) for k in range(3)];vio=(raw[...,3]>0)&(bb>g+15)&(r>g+5)
        L=(r+g+bb)/3.0;lo,hi=np.percentile(L[vio],5),np.percentile(L[vio],95) if vio.any() else (0,1)
        ramp=np.array([hx(h) for h in HEXV[:4]],np.uint8)
        idx=np.clip(((L-lo)/max(1,hi-lo)*4).astype(int),0,3)
        a[...,:3][vio]=ramp[idx[vio]]
    a[...,3]=np.where(a[...,3]>127,255,0);return Image.fromarray(a)

import random
BR=hx('DE9E41');BR2=hx('BE772B');BR3=hx('884B2B');SP1=hx('F2C14E');SP2=hx('FFF6E0');INK=hx('090A14');GRN=hx('75A743');GRN2=hx('468232')
def put(a,x,y,c):
    if 0<=x<a.shape[1] and 0<=y<a.shape[0]: a[y,x]=(*c,255)
def base(i,size):
    im=load64(i);content={64:62,32:30,16:14}[size]
    return im if size==64 else fit(im,size,content)
def goblin_version(i,v,size):
    """v1 = as drawn but smaller; v2 = full size + patches and rivets; v3 = full size, cracked, glowing, sparks (+ the calling's own growth)"""
    rng=random.Random(hash(i)%9973+v)
    k=i.rsplit('_',0)[0]
    scale={1:0.72,2:0.9,3:1.0}[v];content={64:62,32:30,16:14}[size]
    im=load64(i);sub=fit(im,size,max(5,round(content*scale)))
    a=np.array(sub);op=a[...,3]>0
    n=max(1,size//16)
    ys,xs=np.where(op)
    if v>=2 and len(ys):
        # patches: a few lighter brass pixels with a dark pixel beside, and rivets
        for _ in range(2*n+ (2 if v==2 else 0)):
            j=rng.randrange(len(ys));x,y=int(xs[j]),int(ys[j])
            put(a,x,y,BR);
            if x+1<size and a[y,x+1,3]: put(a,x+1,y,BR3)
    if v==3 and len(ys):
        # cracks: dark zig-zag lines with a hot orange pixel beside
        for _ in range(2):
            j=rng.randrange(len(ys));x,y=int(xs[j]),int(ys[j])
            for s in range(3*n+2):
                if 0<=y<size and 0<=x<size and a[y,x,3]: a[y,x]=(*INK,255);
                if 0<=y<size and 0<=x+1<size and a[y,x+1,3]: a[y,x+1]=(*SP1,255)
                y+=1;x+=rng.choice((-1,0,1))
        # glow ring: orange pixels just outside the silhouette, sparse
        dil=np.zeros_like(op)
        for dy in (-1,0,1):
            for dx in (-1,0,1): dil|=np.roll(np.roll(op,dy,0),dx,1)
        ring=dil&~op
        for y,x in zip(*np.where(ring)):
            if (x+y)%3==0: put(a,x,y,BR2)
    if v>=2:
        # sparks around the subject
        for _ in range((3 if v==2 else 7)*n):
            x=rng.randrange(size);y=rng.randrange(size)
            if not a[y,x,3] and any(a[min(size-1,max(0,y+dy)),min(size-1,max(0,x+dx)),3] for dy in(-2,0,2) for dx in(-2,0,2)): put(a,x,y,SP2 if rng.random()<.5 else SP1)
    return Image.fromarray(a)

SUN=hx('F2C14E');SUN2=hx('E8C170');CREAM=hx('FFF6E0');STONE=hx('819796');STONE2=hx('577277');STONE3=hx('394A50');INKB=hx('3C5E8B');WOOD=hx('884B2B')
def canvas(size): return np.zeros((size,size,4),np.uint8)
def rect(a,x0,y0,x1,y1,c):
    for y in range(y0,y1+1):
        for x in range(x0,x1+1): put(a,x,y,c)
def outline(a):
    op=a[...,3]>0;dil=np.zeros_like(op)
    for dy in (-1,0,1):
        for dx in (-1,0,1): dil|=np.roll(np.roll(op,dy,0),dx,1)
    for y,x in zip(*np.where(dil&~op)): a[y,x]=(*INK,255)
    return a
def troll_day(i,size):
    k=size/32.0;a=canvas(size)
    def R(x0,y0,x1,y1,c): rect(a,round(x0*k),round(y0*k),max(round(x0*k),round(x1*k)-(1 if size==16 else 0)),max(round(y0*k),round(y1*k)-(1 if size==16 else 0)),c)
    call=i.split('_')[0]
    sun=lambda cx,cy,r: [put(a,round((cx+dx)*k),round((cy+dy)*k),SUN) for dx in range(-r,r+1) for dy in range(-r,r+1) if dx*dx+dy*dy<=r*r+1]
    if call=='warrior':      # guard: a sun-lit stone slab held up
        R(8,6,23,27,STONE2);R(9,7,22,26,STONE);R(9,7,22,9,SUN2);R(9,14,14,26,STONE2);sun(16,3,2)
    elif call=='mage':       # guard 4 + 2 ink: smaller slab with an ink drop in front
        R(6,8,19,27,STONE2);R(7,9,18,26,STONE);R(7,9,18,11,SUN2);sun(20,5,2)
        R(21,17,25,24,INKB);R(22,15,24,16,INKB)
    elif call=='ranger':     # readies the next shot: a bow and one sun-gold arrow laid on the string
        for y in range(6,27):
            x=10-((y-16)**2)/22.0;put(a,round(x*k),round(y*k),WOOD)
        for y in range(7,26): put(a,round(11.5*k),round(y*k),STONE)
        R(4,15,26,16,SUN);R(26,14,29,17,CREAM);R(3,13,6,18,SUN2)
    elif call=='rogue':      # softens a blow: a dagger with a rounded blunt tip in a cushion of pale gold
        R(8,18,24,20,STONE);R(7,16,9,22,WOOD);R(24,17,27,21,STONE2);R(12,22,22,25,SUN2);R(13,13,21,15,SUN2);R(15,11,19,12,CREAM)
    elif call=='cleric':     # heals: warm gold rings, no flame
        for r,c in ((13,SUN2),(9,SUN),(5,CREAM)):
            for ang in range(0,360,6):
                import math
                put(a,round((16+r*math.cos(math.radians(ang)))*k),round((16+r*math.sin(math.radians(ang)))*k),c)
        R(15,15,17,17,CREAM)
    return Image.fromarray(outline(a) if size>=32 else a)

CALL=['warrior','ranger','rogue','cleric','mage'];PEOPLE=['goblin','human','naga','troll','voidkin']
def face_id(c,p): return [i for i in PICK if i.startswith(c+'_'+p+'_')][0]
def make_all(out='art/handoff/people-faces'):
    for d in (out,out+'/32',out+'/64'): os.makedirs(d,exist_ok=True)
    made={}
    for i in PICK:
        peo=i.split('_')[1]
        if peo=='goblin':
            for v in (1,2,3):
                nid=i if v==1 else f'{i}_{v}'
                for size in (16,32):
                    im=goblin_version(i,v,size);im.save((out if size==16 else out+'/32')+f'/{nid}.png')
                if v==1: load64(i).save(out+f'/64/{nid}.png')
                made[nid]=1
        else:
            for size in (16,32): base(i,size).save((out if size==16 else out+'/32')+f'/{i}.png')
            load64(i).save(out+f'/64/{i}.png');made[i]=1
            if peo=='troll':
                nid=i+'_day'
                for size in (16,32): troll_day(nid,size).save((out if size==16 else out+'/32')+f'/{nid}.png')
                made[nid]=1
    return made

# ---------- round 2 (Manager polish): hand-drawn 16 px sources, goblin v3 redone, day pictures, naga mage ----------
import math
C16={k:hx(v) for k,v in dict(k='090A14',w='FFF6E0',y='F2C14E',o='DE9E41',O='BE772B',d='884B2B',n='4D2B32',g='A8B5B2',G='577277',h='394A50',r='A53030',R='CF573C',e='75A743',E='468232',c='73BED3',C='A4DDDB',b='4F8FBA',B='3C5E8B',N='AD7757',s='D7B594').items()}
def P16(): return np.zeros((16,16,4),np.uint8)
def px(a,x,y,k):
    x,y=int(round(x)),int(round(y))
    if 0<=x<16 and 0<=y<16: a[y,x]=(*C16[k],255)
def line(a,p,q,k,th=1):
    n=int(max(abs(q[0]-p[0]),abs(q[1]-p[1]))*2)+1
    for t in range(n+1):
        x=p[0]+(q[0]-p[0])*t/n;y=p[1]+(q[1]-p[1])*t/n
        px(a,x,y,k)
        if th>1: px(a,x+1,y,k);px(a,x,y+1,k) if th>2 else None
def disc(a,cx,cy,r,k):
    for y in range(16):
        for x in range(16):
            if (x-cx)**2+(y-cy)**2<=r*r: px(a,x,y,k)
def ink(a):
    op=a[...,3]>0;dil=np.zeros_like(op)
    for dy in (-1,0,1):
        for dx in (-1,0,1):
            if dx==0 and dy==0: continue
            s=np.roll(np.roll(op,dy,0),dx,1)
            if dy or dx: dil|=s
    for y,x in zip(*np.where(dil&~op)):
        if 0<=y<16 and 0<=x<16: a[y,x]=(*C16['k'],255)
    return a
def crossbow16(nb):
    a=P16()
    offs={1:[0],3:[-3,0,3],5:[-4,-2,0,2,4]}[nb]
    for t in range(-62,63,8):           # the bow, a ')' facing right
        ang=math.radians(t);px(a,6.5+5.5*math.cos(ang),7.5+6.5*math.sin(ang),'O')
    for t in range(-62,63,8): px(a,7.5+5.5*math.cos(math.radians(t)),7.5+6.5*math.sin(math.radians(t)),'o')
    line(a,(7,2),(7,13),'G')            # the string
    for oy in offs:
        y=7.5+oy
        line(a,(2,y),(12,y),'d');px(a,1,y,'R');px(a,0,y,'y');px(a,13,y,'g');px(a,14,y,'w')
    return ink(a)
def human_ranger16():
    a=P16()
    for y in range(16):
        for x in range(16):
            d=(x-11)**2+(y-7.5)**2
            if 5.3<=d<=21: a[y,x]=(*C16['y'],255)
            elif d<5.3 and d>1.5: a[y,x]=(*C16['O'],255) if False else (0,0,0,0)
    px(a,11,7,'r');px(a,11,8,'r');px(a,10,7,'r');px(a,10,8,'r')
    line(a,(0,7.5),(9.5,7.5),'o');line(a,(0,8.5),(9.5,8.5),'O');px(a,10,7,'w');px(a,10,8,'w');px(a,9,6,'w');px(a,9,9,'w')
    px(a,0,5,'y');px(a,1,6,'y');px(a,0,11,'y');px(a,1,10,'y')
    return ink(a)
def naga_ranger16():
    a=P16()
    for cx,dx,col in ((7.5,0,'C'),(5,-2,'c'),(10,2,'c')):
        for t in range(0,9): px(a,cx+dx*t/8*1.6+(0),11-t*1.0,col)
    for y in range(2,9): px(a,7,y,'C');px(a,8,y,'C')
    for x,y in ((5,3),(10,3),(4,6),(11,6),(3,9),(12,9)): px(a,x,y,'w')
    px(a,7,1,'w');px(a,8,1,'w');px(a,6,2,'w');px(a,9,2,'w')
    for x0,x1 in ((3,6),(12,9),(1,5),(14,10)): line(a,(x0,14),(x1,11),'N')
    line(a,(5,12),(10,12),'d');line(a,(4,13),(11,13),'n')
    for x in range(4,12): px(a,x,11,'b')
    return ink(a)
def troll_ranger16():
    a=P16()
    for k,(x0,y0) in enumerate(((1,13),(1,9),(5,13))):
        line(a,(x0,y0),(x0+9,y0-9),'B',2);line(a,(x0+3,y0-3),(x0+9,y0-9),'c');px(a,x0+10,y0-10,'w');px(a,x0+9,y0-10,'C');px(a,x0+10,y0-9,'C')
    return ink(a)
def rogue_human16():
    a=P16()
    line(a,(4,12),(12,4),'g',2);line(a,(5,11),(11,5),'w')
    line(a,(3,8),(8,13),'o',2)        # guard
    line(a,(1,14),(4,11),'d',2)       # hilt
    line(a,(12,4),(14,2),'w')
    for (x0,y0,x1,y1) in ((0,9,2,9),(0,11,3,11),(1,7,3,7)): line(a,(x0,y0),(x1,y1),'y')
    return ink(a)
def goblin_cleric16():
    a=P16()
    for y in range(8,13):
        for x in range(1,9): px(a,x,y,'O')
    for x in range(1,9): px(a,x,8,'o');px(a,x,12,'d')
    px(a,2,10,'k');px(a,6,10,'k');px(a,4,9,'y');px(a,4,11,'y')
    for y in range(4,9): px(a,9,y,'o');px(a,10,y,'O')
    line(a,(9,4),(11,4),'o')
    disc(a,12,3,2.2,'w');px(a,14,4,'g');px(a,10,1,'g');px(a,13,0,'g')
    px(a,10,10,'y');px(a,12,9,'y');px(a,11,12,'w')
    for x in range(2,8): px(a,x,13,'d')
    return ink(a)
def goblin_mage16():
    a=P16()
    for y in range(7,14):
        for x in range(2,6): px(a,x,y,'O')
    for y in range(7,14): px(a,2,y,'o');px(a,5,y,'d')
    for x in range(1,7): px(a,x,13,'d');px(a,x,14,'d')
    line(a,(3,7),(5,3),'G',1);line(a,(4,3),(7,3),'g')
    # flame at the spout
    for (x,y,k) in ((7,7,'R'),(8,6,'R'),(9,5,'o'),(10,4,'o'),(8,7,'o'),(9,6,'y'),(10,5,'y'),(11,3,'w'),(10,6,'R'),(8,8,'R'),(9,7,'R'),(11,4,'y'),(12,2,'y')): px(a,x,y,k)
    for x,y in ((13,4),(12,6),(11,1),(14,3)): px(a,x,y,'y')
    return ink(a)
HAND16={'ranger_goblin_arrows':lambda:crossbow16(1),'ranger_human_mark':human_ranger16,'ranger_naga_roots':naga_ranger16,'ranger_troll_volley':troll_ranger16,
'rogue_human_untouched':rogue_human16,'cleric_goblin_machine':goblin_cleric16,'mage_goblin_spark':goblin_mage16}
if __name__=='__main__':
    S=Image.new('RGBA',(9*110,3*110),(16,16,24,255))
    items=[crossbow16(1),crossbow16(3),crossbow16(5),human_ranger16(),naga_ranger16(),troll_ranger16(),rogue_human16(),goblin_cleric16(),goblin_mage16()]
    for k,a in enumerate(items): S.alpha_composite(Image.fromarray(a).resize((96,96),Image.NEAREST),(k*110+4,4))
    S.convert('RGB').save('/tmp/trs/h16.png')

# ---- goblin versions, round 2 ----
WORK={'warrior_goblin_hammer':(0.30,0.22),'rogue_goblin_stink':(0.78,0.18),'cleric_goblin_machine':(0.78,0.15),'mage_goblin_spark':(0.82,0.18),'ranger_goblin_arrows':(0.95,0.5)}
def source(i,size):
    if size==16 and i in HAND16: return Image.fromarray(HAND16[i]())
    return load64(i)
def goblin_version2(i,v,size):
    rng=random.Random(abs(hash(i))%9973+v)
    content={64:60,32:29,16:14}[size]
    if i=='ranger_goblin_arrows':
        nb={1:1,2:3,3:5}[v]
        if size==16: a=crossbow16(nb)
        else:
            base=crossbow16(nb);big=Image.fromarray(base).resize((size,size),Image.NEAREST)
            a=np.array(big) if True else None
            a=np.array(big)
        sub=Image.fromarray(a)
        a=np.array(sub)
    else:
        scale=({1:0.86,2:1.0,3:1.0} if size==16 else {1:0.72,2:0.9,3:0.9})[v];sub=fit(source(i,size),size,max(6,round(content*scale)));a=np.array(sub)
    op=a[...,3]>0;n=max(1,size//16);ys,xs=np.where(op)
    if v==2 and i!='ranger_goblin_arrows' and len(ys):
        for _ in range(2*n+2):
            j=rng.randrange(len(ys));x,y=int(xs[j]),int(ys[j]);put(a,x,y,BR)
            if x+1<size and a[y,x+1,3]: put(a,x+1,y,BR3)
    if v==3 and i!='ranger_goblin_arrows' and len(ys):
        th=max(1,size//32+ (1 if size==64 else 0))
        for _ in range(3 if size>=32 else 2):
            j=rng.randrange(len(ys));x,y=int(xs[j]),int(ys[j])
            for st in range(3*n+3):
                for t in range(th):
                    if 0<=y<size and 0<=x+t<size and a[y,x+t,3]: a[y,x+t]=(*BR,255) if False else (*hx('CF573C'),255)
                y+=1;x+=rng.choice((-1,0,1))
    if v==3:
        ys,xs=np.where(a[...,3]>0)
        if len(ys):
            fx,fy=WORK.get(i,(0.8,0.2));x0,x1,y0,y1=xs.min(),xs.max(),ys.min(),ys.max()
            wx=int(x0+fx*(x1-x0));wy=int(y0+fy*(y1-y0));sz=2 if size>=32 else 1
            cols=[SP1,SP2,BR,SP1,SP2,BR,SP1,SP2]
            for k in range(8 if size>=32 else 6):
                ang=k/8*2*math.pi+rng.random()*0.5;r=(5 if size>=32 else 3)+rng.random()*(3 if size>=32 else 2)
                sx=int(wx+r*math.cos(ang));sy=int(wy+r*math.sin(ang))
                for dx in range(sz):
                    for dy in range(sz):
                        if not(0<=sy+dy<size and 0<=sx+dx<size and a[sy+dy,sx+dx,3]): put(a,sx+dx,sy+dy,cols[k%len(cols)])
    return Image.fromarray(a)
def disk(r):
    y,x=np.ogrid[-r:r+1,-r:r+1];return x*x+y*y<=r*r
def naga_mage_fixed():
    im=load64('mage_naga_tide').transpose(Image.FLIP_LEFT_RIGHT);a=np.array(im);op=a[...,3]>0
    # close the hook: fill a polygon joining the tip to the stem, teal like its neighbours, ink edge on the open sides
    poly=Image.new('L',(64,64),0);ImageDraw.Draw(poly).polygon([(43,27),(49,27),(49,30),(45,33),(41,35),(38,31)],fill=255)
    m=(np.array(poly)>0)&~op
    idx=ndi.distance_transform_edt(~op,return_distances=False,return_indices=True)
    for y,x in zip(*np.where(m)): a[y,x]=a[idx[0][y,x],idx[1][y,x]];a[y,x,3]=255
    cl=op|m;dil=ndi.binary_dilation(cl)&~cl
    for y,x in zip(*np.where(dil&(np.arange(64)[:,None]>=26)&(np.arange(64)[:,None]<=36)&(np.arange(64)[None,:]>=36))): a[y,x]=(*INK,255)
    return Image.fromarray(a)

# ---- round 2 assembly ----
from PIL import ImageDraw
from scipy import ndimage as ndi
DAYPIX={'warrior_troll_rite_day':'warrior_troll_rite_day_1','ranger_troll_volley_day':'ranger_troll_volley_day_1','rogue_troll_faces_day':'rogue_troll_faces_day_1'}
def gold_recolour(i,top_cream=False):
    RAMP=[hx(h) for h in ('341C27','884B2B','BE772B','DE9E41','E8C170','F2C14E')] if not top_cream else [hx(h) for h in ('341C27','884B2B','BE772B','DE9E41','E8C170','FFF6E0')]
    im=load64(i);a=np.array(im);r,g,b=[a[...,k].astype(int) for k in range(3)]
    blue=(a[...,3]>0)&(b>r+8)&(b>=g-6);L=(r+g+b)/3.0;lo,hi=np.percentile(L[blue],3),np.percentile(L[blue],97)
    idx=np.clip(((L-lo)/max(1,hi-lo)*5.999).astype(int),0,5)
    for y,x in zip(*np.where(blue)): a[y,x,:3]=RAMP[idx[y,x]]
    return Image.fromarray(a)
def load_day(nid):
    if nid in DAYPIX:
        im=Image.open(f'art/pixellab-faces/raw/{DAYPIX[nid][:-2]}_1.png').convert('RGBA');a=np.array(im);a[...,3]=np.where(a[...,3]>127,255,0)
        b=np.array(remap(Image.fromarray(a)));a[...,:3]=b[...,:3];return Image.fromarray(a)
    if nid=='cleric_troll_song_day': return gold_recolour('cleric_troll_song',True)
    if nid=='mage_troll_rite_day': return gold_recolour('mage_troll_rite',False)
def pic64(i):
    if i=='mage_naga_tide': return naga_mage_fixed()
    return load64(i)
def make_all2(out='art/handoff/people-faces'):
    import shutil
    for d in ('',  '/32','/64','/192'):
        os.makedirs(out+d,exist_ok=True)
    def save(im,nid,size):
        d={16:'',32:'/32',64:'/64',192:'/192'}[size];im.save(f'{out}{d}/{nid}.png')
    made=[]
    for i in PICK:
        peo=i.split('_')[1]
        if peo=='goblin':
            for v in (1,2,3):
                nid=i if v==1 else f'{i}_{v}'
                for size in (16,32,64):
                    if size==64 and v==1: im=load64(i)
                    else:
                        im=goblin_version2(i,v,size) if not(size==64 and i!='ranger_goblin_arrows') else goblin_full64(i,v)
                    save(im,nid,size)
                save(Image.open(f'{out}/64/{nid}.png').resize((192,192),Image.NEAREST),nid,192);made.append(nid)
        else:
            im64=pic64(i);save(im64,i,64);save(im64.resize((192,192),Image.NEAREST),i,192);save(fit(im64,32,30),i,32)
            save(Image.fromarray(HAND16[i]()) if i in HAND16 else fit(im64,16,14),i,16);made.append(i)
            if peo=='troll':
                nid=i+'_day';d64=load_day(nid);save(d64,nid,64);save(d64.resize((192,192),Image.NEAREST),nid,192);save(fit(d64,32,30),nid,32);save(fit(d64,16,14),nid,16);made.append(nid)
    return made
def goblin_full64(i,v):
    """64 px goblin versions at full size: v2 patches and rivets, v3 solid hot seams and a chunky spark burst"""
    rng=random.Random(abs(hash(i))%9973+v);a=np.array(load64(i));op=a[...,3]>0;ys,xs=np.where(op)
    if v==2:
        for _ in range(6):
            j=rng.randrange(len(ys));x,y=int(xs[j]),int(ys[j]);put(a,x,y,BR);put(a,x+1,y,BR3) if a[y,min(63,x+1),3] else None
            put(a,x,y+1,BR) if a[min(63,y+1),x,3] else None
    if v==3:
        for _ in range(3):
            j=rng.randrange(len(ys));x,y=int(xs[j]),int(ys[j])
            for st in range(12):
                for t in (0,1):
                    if 0<=y<64 and 0<=x+t<64 and a[y,x+t,3]: a[y,x+t]=(*hx('CF573C'),255)
                y+=1;x+=rng.choice((-1,0,1))
        fx,fy=WORK.get(i,(0.8,0.2));x0,x1,y0,y1=xs.min(),xs.max(),ys.min(),ys.max();wx=int(x0+fx*(x1-x0));wy=int(y0+fy*(y1-y0))
        cols=[SP1,SP2,BR]
        for k in range(8):
            ang=k/8*2*math.pi+rng.random()*0.5;r=9+rng.random()*6;sx=int(wx+r*math.cos(ang));sy=int(wy+r*math.sin(ang))
            for dx in range(2):
                for dy in range(2):
                    if 0<=sx+dx<64 and 0<=sy+dy<64 and not a[sy+dy,sx+dx,3]: put(a,sx+dx,sy+dy,cols[k%3])
    return Image.fromarray(a)

# ---------- round 3: goblin versions (v3 = PixelLab picture, v2 = v1 + ONE big added part, by hand) ----------
V3={'warrior_goblin_hammer':'warrior_goblin_hammer_3_1','ranger_goblin_arrows':'ranger_goblin_arrows_3_1','rogue_goblin_stink':'rogue_goblin_stink_3_1','cleric_goblin_machine':'cleric_goblin_machine_3_1','mage_goblin_spark':'mage_goblin_spark_3_1'}
def load_raw_remap(name):
    im=Image.open(f'art/pixellab-faces/raw/{name}.png').convert('RGBA');a=np.array(im);a[...,3]=np.where(a[...,3]>127,255,0)
    b=np.array(remap(Image.fromarray(a)));a[...,:3]=b[...,:3];a[...,3]=np.where(a[...,3]>127,255,0);return Image.fromarray(a)
def part_outline(a,mask):
    dil=ndi.binary_dilation(mask,structure=np.ones((3,3)))&~mask&(a[...,3]==0)
    for y,x in zip(*np.where(dil)): a[y,x]=(*INK,255)
def rect_m(m,x0,y0,x1,y1): m[y0:y1+1,x0:x1+1]=True
def v2_64(i):
    a=np.array(load64(i));H=64;new=np.zeros((H,H),bool)
    BRL,BRM,BRD=BR,BR2,BR3
    def fill(mask,cols,shade=None):
        ys,xs=np.where(mask)
        for y,x in zip(ys,xs):
            a[y,x]=(*cols[0],255)
    if i=='warrior_goblin_hammer':         # the hammer's smoking pipe
        m=np.zeros((H,H),bool);rect_m(m,24,4,28,13);fill(m,[BRM]);a[4:14,24]=(*BRL,255);a[4:14,28]=(*BRD,255);rect_m(m,23,3,29,5);a[3:6,23:30]=(*BRL,255)
        pm=np.zeros((H,H),bool)
        for (cx,cy,r) in ((26,1,2),(30,0,2),(22,0,2)):
            for y in range(H):
                for x in range(H):
                    if (x-cx)**2+(y-cy)**2<=r*r and 0<=y<4: a[y,x]=(*hx('C7CFCC'),255);pm[y,x]=True
        part_outline(a,m|pm)
    if i=='ranger_goblin_arrows':          # two more bolts (three in all)
        for cy in (21,39):
            m=np.zeros((H,H),bool)
            rect_m(m,14,cy,56,cy+1);a[cy:cy+2,14:57]=(*hx('884B2B'),255);a[cy,14:57]=(*hx('AD7757'),255)
            a[cy-1:cy+3,6:14]=(*hx('CF573C'),255);a[cy:cy+2,4:8]=(*SP1,255);a[cy-1:cy+3,57:62]=(*hx('A8B5B2'),255);a[cy:cy+2,60:63]=(*hx('FFF6E0'),255)
            m[cy-1:cy+3,4:63]=True;part_outline(a,m)
    if i=='rogue_goblin_stink':            # a second fuse with a flame, and a bigger second cloud
        m=np.zeros((H,H),bool);rect_m(m,33,22,35,30);a[22:31,33:36]=(*hx('4D2B32'),255)
        for y in range(12,22):
            for x in range(31,38):
                if (x-34)**2/5+(y-17)**2/30<=1: a[y,x]=(*hx('CF573C'),255) if y>15 else (*SP1,255);m[y,x]=True
        m[22:31,33:36]=True;part_outline(a,m)
        cm=np.zeros((H,H),bool)
        for (cx,cy,r) in ((54,30,6),(58,24,5),(50,35,4)):
            for y in range(H):
                for x in range(H):
                    if (x-cx)**2+(y-cy)**2<=r*r: a[y,x]=(*GRN,255) if (x+y)%5 else (*GRN2,255);cm[y,x]=True
        part_outline(a,cm)
    if i=='cleric_goblin_machine':         # a second chimney with its own steam
        m=np.zeros((H,H),bool);rect_m(m,37,22,41,34);a[22:35,37:42]=(*BRM,255);a[22:35,37]=(*BRL,255);a[22:35,41]=(*BRD,255);a[20:23,36:43]=(*BRL,255);rect_m(m,36,20,42,34)
        sm=np.zeros((H,H),bool)
        for (cx,cy,r) in ((39,15,4),(36,11,3),(42,10,3)):
            for y in range(H):
                for x in range(H):
                    if (x-cx)**2+(y-cy)**2<=r*r: a[y,x]=(*hx('EBEDE9'),255);sm[y,x]=True
        part_outline(a,m|sm)
    if i=='mage_goblin_spark':             # a second nozzle with its own small flame
        m=np.zeros((H,H),bool);rect_m(m,44,38,54,42);a[38:43,44:55]=(*BRM,255);a[38,44:55]=(*BRL,255);a[42,44:55]=(*BRD,255);a[36:45,53:56]=(*BRL,255);rect_m(m,53,36,55,44)
        fm=np.zeros((H,H),bool)
        for (cx,cy,r,c) in ((59,40,4,hx('CF573C')),(60,40,3,SP1),(61,40,1,hx('FFF6E0'))):
            for y in range(H):
                for x in range(H):
                    if ((x-cx)/1.6)**2+(y-cy)**2<=r*r: a[y,x]=(*c,255);fm[y,x]=True
        part_outline(a,m|fm)
    return Image.fromarray(a)
def goblin_set(i):
    """returns {(v,size): image}"""
    v1=load64(i);v2=v2_64(i);v3=load_raw_remap(V3[i]) if i!='ranger_goblin_arrows' else load_raw_remap(V3[i])
    out={}
    out[(1,64)]=v1;out[(2,64)]=v2;out[(3,64)]=v3
    out[(1,32)]=fit(v1,32,22);out[(2,32)]=fit(v2,32,26);out[(3,32)]=fit(v3,32,30)
    # 16 px: three silhouettes that differ: small, with the extra part, large with a hot orange crack
    h=HAND16.get(i)
    if i=='ranger_goblin_arrows':
        out[(1,16)]=fit(Image.fromarray(crossbow16(1)),16,11);out[(2,16)]=Image.fromarray(crossbow16(3));out[(3,16)]=Image.fromarray(crossbow16(5))
    else:
        src1=Image.fromarray(h()) if h else v1
        out[(1,16)]=src1 if h else fit(v1,16,12)
        out[(2,16)]=add16_part(i,src1) if h else fit(v2,16,15)
        b=np.array(fit(v3,16,16));ys,xs=np.where(b[...,3]>0)
        if len(ys):
            cx=int(np.median(xs));cy=int(np.median(ys))
            for k in range(5): put(b,cx+(k%2)-1 if True else cx,cy-2+k,hx('CF573C'));put(b,cx+(k%2),cy-2+k,SP1) if False else None
        out[(3,16)]=Image.fromarray(b)
    return out
def add16_part(i,im):
    a=np.array(im)
    if i=='cleric_goblin_machine':          # a second chimney
        for y in range(3,9): put(a,12,y,BR2);put(a,13,y,BR3)
        put(a,12,2,BR);put(a,13,2,BR);put(a,13,0,hx('EBEDE9'));put(a,12,1,hx('EBEDE9'))
    if i=='mage_goblin_spark':              # a second nozzle with a small flame
        for x in range(6,11): put(a,x,10,BR2);put(a,x,11,BR3)
        put(a,11,10,hx('CF573C'));put(a,12,9,SP1);put(a,12,10,SP1);put(a,13,10,hx('FFF6E0'))
    return Image.fromarray(a)

def make_all3(out='art/handoff/people-faces'):
    import shutil
    shutil.rmtree(out,ignore_errors=True)
    for d in ('','/32','/64','/192'): os.makedirs(out+d,exist_ok=True)
    def save(im,nid,size):
        d={16:'',32:'/32',64:'/64',192:'/192'}[size];im.save(f'{out}{d}/{nid}.png')
    made=[]
    for i in PICK:
        peo=i.split('_')[1]
        if peo=='goblin':
            gs=goblin_set(i)
            for v in (1,2,3):
                nid=i if v==1 else f'{i}_{v}'
                for size in (16,32,64): save(gs[(v,size)],nid,size)
                save(gs[(v,64)].resize((192,192),Image.NEAREST),nid,192);made.append(nid)
        else:
            im64=pic64(i);save(im64,i,64);save(im64.resize((192,192),Image.NEAREST),i,192);save(fit(im64,32,30),i,32)
            save(Image.fromarray(HAND16[i]()) if i in HAND16 else fit(im64,16,14),i,16);made.append(i)
            if peo=='troll':
                nid=i+'_day';d64=load_day(nid);save(d64,nid,64);save(d64.resize((192,192),Image.NEAREST),nid,192);save(fit(d64,32,30),nid,32);save(fit(d64,16,14),nid,16);made.append(nid)
    return made
