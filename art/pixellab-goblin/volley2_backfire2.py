import sys,os,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/clips/'
BLK=(0,0,0,255);LIGHT=(163,179,186,255);MID=(89,100,109,255);DARK=(42,45,52,255);INK=(9,10,20,255);STONE=(70,80,94,255);EDGE=(89,100,109,255);FL=(255,246,224,255);EMB=(255,140,20,255);EMB2=(255,190,60,255)
plate=Image.open('art/handoff/brutalist/floor_galleries_vast.png').convert('RGBA');floor=plate.crop((100,350,260,478))
def gif(frames,durs,name,impact):
    g=[]
    for c in frames:
        f=floor.copy();f.alpha_composite(c);g.append(f.resize((320,256),Image.NEAREST).convert('P',palette=Image.ADAPTIVE))
    g[0].save(D+name+'.gif',save_all=True,append_images=g[1:],duration=durs,loop=0,disposal=2)
    frames[impact].save(D+name+'_impact.png')
    for i,c in enumerate(frames): c.save(D+f'{name}_f{i}.png')
    cols=5;rows=(len(frames)+cols-1)//cols;sh=Image.new('RGBA',(cols*324,rows*260),(46,54,68,255))
    for k,c in enumerate(frames):
        f=floor.copy();f.alpha_composite(c);sh.alpha_composite(f.resize((320,256),Image.NEAREST),((k%cols)*324,(k//cols)*260))
    sh.save(D+name+'_sheet.png')
def weapon_on(n,foot=116,cx=80,rot=0):
    a=Image.open(f'art/handoff/goblin-weapons/stills4/{n}_cut_64.png').convert('RGBA') if n!='hammer' else Image.open('art/handoff/goblin-weapons/boom_hammer_slab/slab_hand_64.png').convert('RGBA')
    c=a.crop(a.getbbox())
    if rot: c=Image.fromarray(np.rot90(np.array(c),rot).copy())      # lossless quarter turns (counter-clockwise)
    cv=Image.new('RGBA',(160,128),(0,0,0,0));cv.alpha_composite(c,(cx-c.width//2,foot-c.height));return cv
def rotate_any(im,angle):
    S=4;big=im.resize((im.width*S,im.height*S),Image.NEAREST);r=big.rotate(angle,resample=Image.NEAREST,expand=True)
    a=np.array(resample(r,max(1,r.width//S),max(1,r.height//S)));a[...,3]=np.where(a[...,3]>127,255,0);return Image.fromarray(a)
# ---------------------------------------------------------------- VOLLEY
def bolt_sprite():
    im=Image.new('RGBA',(40,13),(0,0,0,0));d=ImageDraw.Draw(im)
    d.rectangle([0,4,26,4],fill=BLK);d.rectangle([0,5,26,6],fill=LIGHT);d.rectangle([0,7,26,8],fill=MID);d.rectangle([0,9,26,9],fill=BLK)
    d.rectangle([0,5,5,8],fill=DARK)                                      # the tail
    d.polygon([(27,2),(39,6),(27,10)],fill=LIGHT,outline=BLK);d.polygon([(29,4),(35,6),(29,8)],fill=MID)   # stone head
    return im
BOLT=bolt_sprite();BOLT.save(D+'crossbow_bolt_single.png')      # one bolt pointing right, for the game to fire 1 to 7 of them
cb0=weapon_on('crossbow')
cbT=weapon_on('crossbow',rot=1)          # a clean 90 degrees turn: it aims up-right
ys,xs=np.where(np.array(cbT)[...,3]>0);print('turned bbox',xs.min(),xs.max(),ys.min(),ys.max())
muzzle=(int(xs.max())-6,int(ys.min())+8)   # near the top right of the turned crossbow: where the bolts leave
frames=[];durs=[]
def add(c,ms): frames.append(c);durs.append(ms)
add(cb0.copy(),150)
add(cbT.copy(),110)
fan=[-20,0,20]                      # degrees around the up-right direction (bolts point up-right: about 63 degrees above horizontal)
base_ang=63
spr={a:rotate_any(BOLT,base_ang+a) for a in fan}
def streak(c,p0,p1,w=4):
    d=ImageDraw.Draw(c);d.line([p0,p1],fill=INK,width=w)
    d.line([(p0[0]+w//2+1,p0[1]),(p1[0]+w//2+1,p1[1])],fill=EDGE,width=1)    # the dry edge
launch={0:2,1:3,2:4}
for f in range(2,9):
    c=Image.new('RGBA',(160,128),(0,0,0,0))
    t_body=cbT if f<7 else (cbT if f==7 else cb0)
    c.alpha_composite(t_body,(0 if f not in (2,3) else -1,0))
    for k,a in enumerate(fan):
        if f>=launch[k]:
            t=f-launch[k];ang=np.deg2rad(base_ang+a)
            px=int(muzzle[0]+np.cos(ang)*t*18);py=int(muzzle[1]-np.sin(ang)*t*18)
            px+= (a//5)*t
            s=spr[a]
            for tr in (1,2):
                streak(c,(px-int(np.cos(ang)*tr*16),py+int(np.sin(ang)*tr*16)+6),(px-int(np.cos(ang)*(tr*16-10)),py+int(np.sin(ang)*(tr*16-10))+6),w=5-tr)
            if -20<py<128 and px<150: c.alpha_composite(s,(px-s.width//2,py-s.height//2))
    add(c,70 if f<7 else 120)
# put it back
frames.append(cb0.copy());durs.append(150)
gif(frames,durs,'auto_crossbow_volley',4)
# ---------------------------------------------------------------- BACKFIRE: masses of the bought bomb cloud, recoloured to soot
def cloud_mask(i):
    a=np.array(Image.open(f'art/pixellab-goblin/raw/clips/bomb_51/f{i}.png').convert('RGBA'))
    r,g,b,al=[a[...,k].astype(int) for k in range(4)];m=(al>0)&(g>r+10)&(g>b+10)
    lum=(0.3*r+0.6*g+0.1*b)
    full=np.zeros((128,160),bool);full[:,16:144]=m
    l=np.zeros((128,160));l[:,16:144]=lum
    return full,l
def soot_from(i,core=0.0,dx=0,dy=0,sx=1.0,sy=1.0):
    m,l=cloud_mask(i);out=np.zeros((128,160,4),np.uint8)
    ys,xs=np.where(m)
    if len(xs)==0: return out
    lo,hi=np.percentile(l[m],10),np.percentile(l[m],90)
    for y,x in zip(ys,xs):
        t=(l[y,x]-lo)/max(1,hi-lo)
        col=EMB2 if (core>0 and t>0.85) else (EMB if (core>0 and t>0.7) else (INK if t<0.35 else (DARK if t<0.7 else STONE)))
        nx=int(round(80+(x-80)*sx))+dx;ny=int(round(116+(y-116)*sy))+dy
        for oy in range(int(np.ceil(sy))):
            for ox in range(int(np.ceil(sx))):
                yy=ny+oy;xx=nx+ox
                if 0<=yy<128 and 0<=xx<160: out[yy,xx]=col
    return out
def over(b,t):
    o=b.copy();m=t[...,3]>0;o[m]=t[m];return o
def chunks(n,size_rng,spread,t,seed):
    """blocky pieces cut from the weapon's own pixels (14-20 px), broken edges outlined in black, thrown out from its centre"""
    rr=np.random.RandomState(seed);W_=np.array(hw);out=np.zeros((128,160,4),np.uint8)
    ys_,xs_=np.where(W_[...,3]>0);x0,x1,y0,y1=xs_.min(),xs_.max(),ys_.min(),ys_.max()
    for k in range(n):
        for _ in range(30):
            w=rr.randint(14,21);h=rr.randint(12,19);bx=rr.randint(x0,max(x0,x1-w));by=rr.randint(y0,max(y0,y1-h))
            blk=W_[by:by+h,bx:bx+w]
            if (blk[...,3]>0).mean()>0.55: break
        m=np.zeros((h,w),bool);m[:]=True
        # break the corners in steps so it is a rough block
        m[:3,:4]=False if rr.rand()<.6 else m[:3,:4];m[-3:,-5:]=False if rr.rand()<.6 else m[-3:,-5:]
        m&=(blk[...,3]>0)
        e=m&~ndi.binary_erosion(m,border_value=0)
        piece=blk.copy();piece[~m]=0;piece[e]=(0,0,0,255)
        ang=rr.uniform(np.pi*1.05,np.pi*1.95) if k%3 else rr.uniform(-0.25,0.25)+np.pi*(1 if k%2 else 0)
        dist=t*spread*rr.uniform(0.6,1.2);cx=int(bx+w/2-(bx+w/2-80)*0+np.cos(ang)*dist);cy=int(by+h/2-12+np.sin(ang)*dist*0.9+(t*t*3 if t>2 else 0))
        ox=cx-w//2;oy=cy-h//2
        for yy in range(h):
            for xx in range(w):
                if piece[yy,xx,3] and 0<=oy+yy<128 and 0<=ox+xx<160: out[oy+yy,ox+xx]=piece[yy,xx]
    return out
def flat_white(mask): 
    o=np.zeros((128,160,4),np.uint8);o[mask]=FL;return o
hw=weapon_on('hammer')
def backfire(size):
    fr=[];du=[]
    def ad(a,ms):
        fr.append(Image.fromarray(a) if isinstance(a,np.ndarray) else a);du.append(ms)
    W=np.array(hw)
    ad(hw.copy(),150)
    if size=='small':
        # a puff, the weapon jumps
        puff=lambda i,c: soot_from(i,core=c,sx=0.55,sy=0.55,dy=-6)
        jump=lambda dy: np.roll(W,dy,0)
        ad(over(jump(-3),puff(1,1)),70);ad(over(jump(-5),puff(2,1)),70);ad(over(jump(-2),puff(3,0)),90);ad(over(W,puff(4,0)),90)
        ad(over(W,puff(6,0)),90);ad(W.copy(),100)
    elif size=='medium':
        wm=W[...,3]>0
        ad(over(W,soot_from(1,core=1,sx=0.7,sy=0.7,dy=18)),70)
        burst=soot_from(3,core=1,sx=0.9,sy=0.9,dy=6)
        ad(over(W,burst),60)
        ad(flat_white(burst[...,3]>0),50)                           # one white frame in the shape of the burst
        for t,ms in ((1,90),(2,110),(3,90)):
            ad(over(over(W if t<2 else np.zeros_like(W),soot_from(4+t-1,core=1 if t==1 else 0,sx=0.95,sy=0.95,dy=4)),chunks(5,(28,40),26,t,3)),ms)
        ad(over(soot_from(7,sx=0.9,sy=0.9,dy=4),chunks(5,(28,40),30,4,3)),90)
        ad(over(soot_from(8,sx=0.8,sy=0.8,dy=8),np.zeros_like(W)),100)
    else:
        ad(over(W,soot_from(2,core=1,sx=0.9,sy=1.0,dy=0)),60)
        col1=soot_from(4,core=1,sx=1.2,sy=1.12,dy=0)
        ad(over(W,col1),60)
        ad(flat_white(col1[...,3]>0),50)
        for t,ms in ((1,90),(2,120),(3,90)):
            col=soot_from(5+min(t,2)-1,core=1 if t==1 else 0,sx=1.2,sy=1.12,dy=0)
            ad(over(col,chunks(8,(34,52),36,t,9)),ms)
        ad(over(soot_from(7,sx=1.2,sy=1.1,dy=0),chunks(8,(34,52),44,4,9)),110)
        ad(soot_from(8,sx=1.15,sy=1.0,dy=0),110)
    gif(fr,du,f'backfire_{size}',3)
for s in ('small','medium','large'): backfire(s)
print('ok')
