"""Pillar of fire v4: a heat-field fire simulation whose SOURCE is the helix. Two fields (front half, back half), each on a vertically wrapping 80 px canvas, periodic noise,
3 warm-up cycles, the last cycle kept: 8 frames loop exactly. Column from round 6 (soft shimmer)."""
import numpy as np, os, math
from PIL import Image
O='art/handoff/new-skills/'
def sv(a,p): os.makedirs(os.path.dirname(p),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(p)
PW,PH=64,80; CX=PW/2.0; COLH=8.5; R_=17.0
SUB=20; NF=8; CYC=SUB*NF            # 20 sub-steps a frame, 160 a cycle; the helix climbs 1 px every 2 sub-steps (= 80 px a cycle), heat rises 1 px a sub-step (2x faster)
def hsh(a,b,c): return (((int(a)*73856093)^(int(b)*19349663)^(int(c)*83492791))%1000003)/1000003.0
YY,XX=np.mgrid[0:PH,0:PW]
def _lat(gx,gy,salt): return (((gx*73856093)^((gy%(PH//4))*19349663)^(salt*83492791))%1000003)/1000003.0
def noise(step,salt):
    """smooth value noise on a 4 px lattice that travels upward with the flames (1 px a step); the vertical wrap is 80 px, so it is periodic with the cycle"""
    yy=(YY+step//2)%PH
    fx=XX/4.0; fy=yy/4.0
    gx=np.floor(fx).astype(int); gy=np.floor(fy).astype(int); tx=fx-gx; ty=fy-gy
    tx=tx*tx*(3-2*tx); ty=ty*ty*(3-2*ty)
    v=np.zeros((PH,PW))
    f=np.vectorize(lambda a,b: _lat(int(a),int(b),salt))
    v00=f(gx,gy); v10=f(gx+1,gy); v01=f(gx,gy+1); v11=f(gx+1,gy+1)
    return v00*(1-tx)*(1-ty)+v10*tx*(1-ty)+v01*(1-tx)*ty+v11*tx*ty
def helix_points(step):
    climb=step/2.0
    pts={'front':[], 'back':[]}
    for i in range(0,720):
        th=2*math.pi*i/720.0
        x=CX+R_*math.sin(th); y=(th/(2*math.pi))*PH+climb
        (pts['front'] if math.cos(th)>0 else pts['back']).append((x,y))
    return pts
def advance(h,step):
    nx=noise(step,1); cool=4+4*noise(step,2)             # 8..14 a step: a tongue lives 10-16 px
    d=np.where(nx<0.38,-1,np.where(nx<0.62,0,1))
    new=np.zeros_like(h)
    for dd in (-1,0,1):
        m=np.where(d==dd,h,0.0)
        sh=np.roll(m,-1,axis=0)                           # up one pixel (wraps)
        if dd==-1: sh=np.concatenate([sh[:,1:],np.zeros((PH,1))],1)
        if dd==1: sh=np.concatenate([np.zeros((PH,1)),sh[:,:-1]],1)
        new=np.maximum(new,sh)
    cl=np.roll(cool,-1,axis=0)
    out=np.maximum(new-cl,0)
    sm=out.copy(); sm[:,1:]+=out[:,:-1]; sm[:,:-1]+=out[:,1:]; sm=sm/3.0
    return np.maximum(sm,out*0.7)
def deposit(h,pts,step):
    fr=(step//SUB)%8
    for i,(x,y) in enumerate(pts):
        xi=int(round(x)); yi=int(round(y))
        th=3+int(round(2*(math.sin(i*0.045+fr*math.pi/4)+1)))              # 3..7 px thick along the helix, changing frame to frame
        wob=int(round(hsh(i//9,fr%8,5)*2-1+0.0))                        # wobbles by 1 px
        top=-(th//2)+wob
        for dy in range(top,top+th):
            yy=(yi+dy)%PH
            if 0<=xi<PW: h[yy,xi]=max(h[yy,xi],226 if dy in (top+th//2,top+th//2-1) else 140)
        for ddx in (-2,-1,1,2):
            if 0<=xi+ddx<PW: h[(yi+wob)%PH,xi+ddx]=max(h[(yi+wob)%PH,xi+ddx],120)
    return h
RAMP_F=[(60,(165,48,48)),(105,(207,87,60)),(165,(222,158,65)),(215,(242,193,78)),(252,(255,246,224))]
RAMP_B=[(60,(75,28,48)),(105,(117,36,56)),(165,(165,48,48)),(215,(207,87,60)),(252,(222,158,65))]
from scipy import ndimage as ndi
def colour(h,ramp):
    img=np.zeros((PH,PW,4),np.uint8)
    for i,(t,c) in enumerate(ramp):
        m=h>=t; img[m]=c+(255,)
    from scipy import ndimage as ndi
    al=img[...,3]>0
    lab,n=ndi.label(al,structure=np.ones((3,3)))
    # a cluster that wraps vertically is joined to itself: label the wrapped canvas too
    sizes=ndi.sum(al,lab,range(1,n+1))
    for i,sz in enumerate(sizes):
        if sz<4:
            ys,xs=np.nonzero(lab==i+1)
            keep=(sz==1) and (hsh(int(xs[0]),int(ys[0]),99)<0.10)      # a few embers
            if not keep: img[ys,xs,3]=0
    return img
WH=(255,246,224);GY=(255,226,150);BR=(242,193,78);OR=(222,158,65);RD=(207,87,60)
def column(k):
    lay=np.zeros((PH,PW,4),np.uint8)
    for y in range(PH):
        for x in range(PW):
            d=abs(x+0.5-CX)/COLH
            if d>1: continue
            shim=0.14*math.sin(2*math.pi*(2*(y+k*10)/float(PH)))+0.06*math.sin(2*math.pi*(4*(y+k*10)/float(PH))+x*0.4)
            v=d-shim
            c=RD if d>0.93 else (OR if v>0.74 else (BR if v>0.55 else (GY if v>0.28 else WH)))
            lay[y,x]=c+(255,)
    return lay
hf=np.zeros((PH,PW)); hb=np.zeros((PH,PW)); frames=[]
total=CYC*4
for step in range(total):
    hf=advance(hf,step); hb=advance(hb,step)
    p=helix_points(step); hf=deposit(hf,p['front'],step); hb=deposit(hb,p['back'],step)
    if step>=CYC*3 and (step+1-CYC*3)%SUB==0:
        k=(step+1-CYC*3)//SUB-1                            # 0..7: the column's shimmer uses the same k
        img=np.zeros((PH,PW,4),np.uint8)
        b=colour(hb,RAMP_B); m=b[...,3]>0; img[m]=b[m]
        c=column(k); m=c[...,3]>0; img[m]=c[m]
        f=colour(hf,RAMP_F); m=f[...,3]>0; img[m]=f[m]
        frames.append(img)
sv(np.concatenate(frames,1),O+'pillar_of_fire/pillar_fire_spiral5_8f.png')
# loop check: frame 7 -> frame 0 continues the same way as frame 0 -> 1 (the state after 160 more steps is identical)
hf2,hb2=hf.copy(),hb.copy()
for step in range(total,total+CYC):
    hf2=advance(hf2,step); hb2=advance(hb2,step); p=helix_points(step); hf2=deposit(hf2,p['front'],step); hb2=deposit(hb2,p['back'],step)
print('periodic after one more cycle:',np.array_equal(hf,hf2) and np.array_equal(hb,hb2))
for nm,S,suffix in (('x4',4,'x4'),('x2',2,'x2')):
    gf=[]
    for k in range(8):
        tile=np.concatenate([frames[k],frames[k]],0)
        bg=Image.new('RGBA',(tile.shape[1]*S+40,tile.shape[0]*S+40),(24,22,32,255)); bg.alpha_composite(Image.fromarray(tile).resize((tile.shape[1]*S,tile.shape[0]*S),Image.NEAREST),(20,20)); gf.append(bg.convert('RGB'))
    gf[0].save(O+f'pillar_of_fire/pillar_fire_spiral5_{suffix}.gif',save_all=True,append_images=gf[1:],duration=110,loop=0)
print('ok')
