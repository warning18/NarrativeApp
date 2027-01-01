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
