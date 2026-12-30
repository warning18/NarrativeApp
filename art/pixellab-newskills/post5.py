"""Round 5: pillar of fire redrawn (thin straight column, two broad coiling ribbons, 80 px period, 8 frames) after PixelLab look-tries; brush fixed + tilted 20 degrees; small hammers back to the huge one's iron head at every angle; stair steps cleaned."""
import numpy as np, os, math
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
R='art/pixellab-newskills/raw/'; O='art/handoff/new-skills/'
def ld(p): return np.array(Image.open(p).convert('RGBA'))
def sv(a,p): os.makedirs(os.path.dirname(p),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(p)
def hsh(x,y,s=0): return ((x*73856093)^(y*19349663)^(s*83492791))%1000/1000.0
def bbox(a):
    ys,xs=np.nonzero(a[...,3]>0); return xs.min(),xs.max()+1,ys.min(),ys.max()+1
WH=(255,246,224);GY=(255,226,150);BR=(242,193,78);OR=(222,158,65);RD=(207,87,60);DR=(165,48,48);DD=(117,36,56)
# ---------------- pillar: 48 x 80 tile, 8 frames, period 80
PW,PH=48,80; CX=PW/2.0; COLH=8.5; R_=14.0; T=13; NR=1
def helix_y(theta,j,k):
    return ((theta/(2*math.pi))*PH + j*PH/2.0 + k*10) % PH
def ribbon_layer(k,front):
    lay=np.zeros((PH,PW,4),np.uint8); depthmap=np.full((PH,PW),-9.0)
    for j in range(NR):
        for x in range(PW):
            u=(x+0.5-CX)/R_
            if abs(u)>1.0:
                continue
            th=math.asin(u) if front else math.pi-math.asin(u)
            yc=helix_y(th,j,k)
            for y in range(PH):
                dy=min(abs(y-yc),PH-abs(y-yc))
                # broad band: thickness T, a little wider where the ribbon turns at the sides
                half=T/2.0*(1.15-0.35*abs(u)) if front else T/2.0*0.95
                if dy<=half:
                    c=RD if dy>half-1.3 else (OR if dy>half*0.45 else BR)
                    if not front: c=DR if dy>half-1.3 else DD
                    lay[y,x]=c+(255,)
    return lay
def tips(k):
    """ragged licks beyond the ribbon's turning points, standing out up to 12 px each side"""
    lay=np.zeros((PH,PW,4),np.uint8)
    for j in range(NR):
        for side in (-1,1):
            th=side*math.pi/2 if side==1 else -math.pi/2
            yc=helix_y(th,j,k)
            for x in range(PW):
                d=abs(x+0.5-CX)-R_
                if d<-1 or d>11: continue
                for y in range(PH):
                    dy=min(abs(y-yc),PH-abs(y-yc))
                    reach=(1-d/12.0)
                    if (x+0.5-CX)*side<0: continue
                    if dy<=T/2.0*reach*0.9+ (hsh(x,y,k)-0.5)*2.2 and hsh(x,y,31)<0.9*reach+0.15:
                        lay[y,x]=(RD if d>6 else (OR if d>2 else RD))+(255,)
    return lay
def column(k):
    lay=np.zeros((PH,PW,4),np.uint8)
    for y in range(PH):
        for x in range(PW):
            d=abs(x+0.5-CX)/COLH
            if d>1: continue
            n=hsh(x,(y+k*10)%PH,9)
            c=RD if d>0.93 else (OR if d>0.76 else (BR if d>0.55 else (GY if d>0.30 or n<0.15 else WH)))
            lay[y,x]=c+(255,)
    return lay
def comp(dst,src):
    m=src[...,3]>0; dst[m]=src[m]
frames=[]
for k in range(8):
    img=np.zeros((PH,PW,4),np.uint8)
    comp(img,ribbon_layer(k,False)); comp(img,column(k)); comp(img,tips(k)); comp(img,ribbon_layer(k,True))
    frames.append(img)
sv(np.concatenate(frames,1),O+'pillar_of_fire/pillar_fire_spiral2_8f.png')
# GIF x4 on the dark street: two tiles stacked, 8 frames
gf=[]
for k in range(8):
    tile=np.concatenate([frames[k],frames[k]],0)
    bg=Image.new('RGBA',(tile.shape[1]*4+40,tile.shape[0]*4+40),(24,22,32,255)); im=Image.fromarray(tile).resize((tile.shape[1]*4,tile.shape[0]*4),Image.NEAREST)
    bg.alpha_composite(im,(20,20)); gf.append(bg.convert('RGB'))
gf[0].save(O+'pillar_of_fire/pillar_fire_spiral2_x4.gif',save_all=True,append_images=gf[1:],duration=110,loop=0)
print('pillar ok')
# ---------------- brush: no ticks, tip inside the canvas, upright 44x160 slanted ~7 deg, and tilted 20 degrees
br=ld(O+'ink_of_death/brush_fude.png'); x0,x1,y0,y1=bbox(br); b=br[y0:y1,x0:x1].copy()
# drop the stray drops left of the handle: keep the largest connected piece
al=b[...,3]>0; lab,n=ndi.label(al,structure=np.ones((3,3))); keep=lab==(1+int(np.argmax(ndi.sum(al,lab,range(1,n+1)))))
b[~keep]=0
hgt=b.shape[0]
ink_rows=[y for y in range(hgt) if ((b[y,:,:3]==(13,17,26)).all(1)&(b[y,:,3]>0)).any()]
fy=ink_rows[0]; cxb=int(np.mean(np.nonzero(((b[fy,:,:3]==(13,17,26)).all(1))&(b[fy,:,3]>0))[0]))
b[fy:,:,3]=0                                               # erase the old tip, draw a long pointed one
INKB=(13,17,26,255);INK2=(32,46,55,255);HI=(87,114,119,255)
Lt=50
nb=np.zeros((fy+Lt+2,b.shape[1],4),np.uint8); nb[:fy]=b[:fy]
for u in range(Lt):
    t=u/float(Lt)
    w=5.5*math.sin(min(1.0,t/0.30)*math.pi/2)*(1-max(0,(t-0.30))/0.70)**1.1+0.6
    for x in range(int(cxb-w),int(cxb+w)+1):
        if 0<=x<nb.shape[1]: nb[fy+u,x]=INKB
    xl=int(cxb-w)
    if w>2 and 0<=xl+1<nb.shape[1]: nb[fy+u,xl+1]=HI if (u%5)<2 else INK2
b=nb; hgt=b.shape[0]
print('brush bbox',b.shape)
def soften(a,CREAM=(255,246,224,255)):
    o=a.copy()
    for y in range(o.shape[0]):
        for x in range(o.shape[1]):
            if tuple(o[y,x])==CREAM:
                h=((x*73856093)^(y*19349663))%100
                o[y,x]=(0,0,0,0) if h<26 else ((184,172,146,255) if h<60 else (206,196,170,255))
    return o
# upright brush on a canvas with margin; slant by rotating about the tip
def tilt_brush(ang,W,H):
    can=np.zeros((H,W,4),np.uint8); h,w=b.shape[:2]
    tipx=W//2-(w//2-w//2); ox=int(W*0.30) if W<60 else int(W*0.12); oy=H-h-4
    can[oy:oy+h,ox:ox+w]=b
    # rotate clockwise about the tip (bottom centre of the sprite): the handle leans right
    k=6; side=max(W,H)
    big=Image.fromarray(can).resize((W*k,H*k),Image.NEAREST)
    r=np.array(big.rotate(-ang,resample=Image.NEAREST,center=((ox+w//2)*k,(oy+h-1)*k),expand=False))
    out=np.zeros_like(can)
    blocks=r.reshape(H,k,W,k,4).transpose(0,2,1,3,4).reshape(H,W,k*k,4)
    for y in range(H):
        for x in range(W):
            bl=blocks[y,x]; a=bl[:,3]>0
            if a.sum()*10<=k*k*3: continue
            v,c=np.unique(bl[a],axis=0,return_counts=True); out[y,x]=v[c.argmax()]
    return out
up=tilt_brush(7,44,160); sv(soften(up),O+'ink_of_death/brush_huge.png')
t20=tilt_brush(20,96,160); xx0,xx1,yy0,yy1=bbox(t20); sv(soften(t20),O+'ink_of_death/brush_huge_tilt20.png'); print('tilt20 bbox',xx0,xx1,yy0,yy1)
# ---------------- smoothing of stair steps: 3x3 majority on alpha, colours from the nearest kept pixel
def smooth(a):
    al=(a[...,3]>0).astype(int); nb=ndi.convolve(al,np.ones((3,3)),mode='constant')
    new=(nb>=5)
    out=a.copy(); idx=ndi.distance_transform_edt(~(al>0),return_distances=False,return_indices=True)
    fill=new&~(al>0); out[fill]=a[idx[0][fill],idx[1][fill]]
    out[~new,3]=0
    return out
# ---------------- hammers
STL=(163,181,178)
def rot_clean(can,ang,k=6):
    side=can.shape[0]; c=side/2.0
    big=Image.fromarray(can).resize((side*k,side*k),Image.NEAREST)
    r=np.array(big.rotate(-ang,resample=Image.NEAREST,center=(c*k,c*k),expand=False))
    out=np.zeros_like(can)
    blocks=r.reshape(side,k,side,k,4).transpose(0,2,1,3,4).reshape(side,side,k*k,4)
    for y in range(side):
        for x in range(side):
            bl=blocks[y,x]; a=bl[:,3]>0
            if a.sum()*2<=k*k: continue
            v,c2=np.unique(bl[a],axis=0,return_counts=True); out[y,x]=v[c2.argmax()]
    return out
def pose(sprite,ang,pivot,side,clean=True):
    can=np.zeros((side,side,4),np.uint8); h,w=sprite.shape[:2]; c=side//2; px,py=pivot
    can[c-py:c-py+h,c-px:c-px+w]=sprite
    if ang==0: return can
    if ang==90: return np.rot90(can,-1).copy()
    a=rot_clean(can,ang)
    return smooth(a) if clean else a
# huge: re-pose with the smoothing
hu=ld(O+'berserkers_hammer/hammer_huge_head_up.png'); x0,x1,y0,y1=bbox(hu); hs=hu[y0:y1,x0:x1]; hh_,ww_=hs.shape[:2]; side=2*(hh_+6)
for i,ang in enumerate((-20,30,65,90)): sv(pose(hs,ang,(ww_//2,hh_-1),side),O+f'berserkers_hammer/angles/hammer_96_a{i}.png')
sv(pose(hs,45,(ww_//2,hh_-1),side),O+'berserkers_hammer/angles/hammer_96_45.png')
# small ones: round 2's drawings (the huge's iron head and wrapped handle, head DOWN there) turned head up, then posed
for (w,h) in ((16,24),(24,36),(36,52),(52,72)):
    sp=ld(O+f'berserkers_hammer/hammer_{w}x{h}.png')[::-1].copy()          # head up
    x0,x1,y0,y1=bbox(sp); sp=sp[y0:y1,x0:x1]; hh2,ww2=sp.shape[:2]; s2=2*(hh2+4)
    for i,ang in enumerate((-20,45,90)):
        sv(pose(sp,ang,(ww2//2,hh2-1),s2),O+f'berserkers_hammer/angles/hammer_{w}_a{i}.png')
print('done')
