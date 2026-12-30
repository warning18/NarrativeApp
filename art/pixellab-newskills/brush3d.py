"""A fude brush as a small 3D lathe, rendered by script at any pose, reduced to the pixel grid and the Apollo palette (no hand). No generation."""
import numpy as np, math, json, os
from PIL import Image
from scipy import ndimage as ndi
O='art/handoff/new-skills/ink_of_death/brush3d/'
W,H=128,176; SS=4
# palette ramps (dark -> light)
WOOD=[(77,43,50),(122,72,65),(173,119,87),(192,148,115)]
BRASS=[(136,75,43),(190,119,43),(222,158,65),(232,193,112)]
CORD=[(77,43,50),(122,72,65),(173,119,87),(192,148,115)]
INK=[(9,10,20),(13,17,26),(32,46,55),(57,74,80),(87,114,119)]
EDGE=(9,10,20)
LIGHT=np.array([-0.45,-0.55,0.70]); LIGHT/=np.linalg.norm(LIGHT)
LEN_H=96.0; LEN_F=6.0; LEN_HEAD=50.0
def rot(phi,theta,roll):
    p,t,r=map(math.radians,(phi,theta,roll))
    Rz=np.array([[math.cos(p),-math.sin(p),0],[math.sin(p),math.cos(p),0],[0,0,1]])     # lean in the screen plane (+ leans the handle to the right)
    Rx=np.array([[1,0,0],[0,math.cos(t),-math.sin(t)],[0,math.sin(t),math.cos(t)]])       # pitch: + brings the handle's top towards the viewer
    Ry=np.array([[math.cos(r),0,math.sin(r)],[0,1,0],[-math.sin(r),0,math.cos(r)]])       # roll about the brush's own axis
    return Rz@Rx@Ry
def lathe(s0,s1,rfun,ds,col_ramp,nth=None,kind='wood'):
    """points of a surface of revolution about the local +y axis (y downwards, 0 at the loop end), s in [s0,s1]"""
    ss=np.arange(s0,s1,ds); pts=[];nrm=[];ids=[]
    for s in ss:
        r=max(rfun(s),0.05); n=int(max(10,min(120,round(2*math.pi*r/0.22))))
        th=np.linspace(0,2*math.pi,n,endpoint=False)+ (s*0.0)
        dr=(rfun(s+0.2)-rfun(s-0.2))/0.4
        x=r*np.cos(th); z=r*np.sin(th); y=np.full_like(th,s)
        nx=np.cos(th); nz=np.sin(th); ny=np.full_like(th,-dr)
        nn=np.stack([nx,ny,nz],1); nn/=np.linalg.norm(nn,axis=1,keepdims=True)
        pts.append(np.stack([x,y,z],1)); nrm.append(nn); ids.append(np.stack([np.full(n,s),th],1))
    return np.concatenate(pts),np.concatenate(nrm),np.concatenate(ids)
def head_profile(t,press):
    t=min(1.0,max(0.0,t))
    base=7.4*math.sin(min(1.0,t/0.32)*math.pi/2)*max(0.0,1-max(0,(t-0.32))/0.68)**0.95+0.35
    if press>0.05:
        # pressed: the belly spreads flat and wide on the page, the point is lost
        belly=math.sin(min(1.0,max(0.0,(t-0.18)/0.62))*math.pi)
        base=base*(1+0.35*press)+ (10.5*press)*belly**0.8*(t>0.18)
        if t>0.88: base=max(base*0.3,0.4)
    return base

RED=[(65,29,49),(117,36,56),(165,48,48),(207,87,60)]
BEND_K=26.0
def render(phi,theta,roll,bend=(0.0,0.0),press=0.0,persp=0.0,tipxy=(64,150)):
    R=rot(phi,theta,roll)
    layers=[]
    def rh(s):
        r=3.7+0.5*(s/LEN_H)
        for n in (0.22,0.5,0.78):
            r+=0.6*math.exp(-((s/LEN_H-n)*LEN_H/1.4)**2)
        return r
    P,N,S=lathe(3.0,LEN_H,rh,0.2,None); layers.append(dict(P=P,N=N,kind='wood',S=S))
    P,N,S=lathe(LEN_H,LEN_H+LEN_F,lambda s:4.6-0.4*abs((s-LEN_H)/LEN_F-0.5),0.15,None); layers.append(dict(P=P,N=N,kind='brass',S=S))
    hl=LEN_HEAD                                     # the hair does not shrink when pressed
    Fw=np.array([0,LEN_H+LEN_F,0.0])@R.T; dw=np.array([0,1.0,0])@R.T
    wmix=press*press*(3-2*press)                    # smooth blend air -> lying on the page
    Rmax_air=7.4; Rmax_p=11.0                       # at most 1.5x wider than at rest
    ypage=Fw[1]+0.88*hl
    def sstep_(x): x=min(1.0,max(0.0,x)); return x*x*(3-2*x)
    def r_air(t): return head_profile(t,0.0)
    def r_pr(t):
        t=min(1.0,max(0.0,t))
        if t<0.42: return 3.2+(Rmax_p-3.2)*sstep_(t/0.42)
        return Rmax_p*max(0.0,1-(t-0.42)/0.58)**1.15+0.4
    def spine(t):
        air=Fw+dw*(t*hl)+np.array([bend[0]*BEND_K,bend[1]*BEND_K,0])*t*t
        # pressed: leaves the ferrule along the handle as a narrow neck, widens into a fan lying on the page, then sweeps LEFT into a long tapering tail in the ink
        P0=Fw; P1=Fw+dw*0.30*hl; P3=np.array([Fw[0]-0.80*hl,ypage-0.5,Fw[2]]); P2=np.array([Fw[0]-0.42*hl,ypage-r_pr(0.55)-0.3,Fw[2]])
        u=t; pr=(1-u)**3*P0+3*(1-u)**2*u*P1+3*(1-u)*u**2*P2+u**3*P3
        # the fan's centre sits one radius above the page, so its under edge is flat on the page line
        w_t=sstep_((t-0.18)/0.3)
        pr=pr.copy(); pr[1]=(1-w_t)*pr[1]+w_t*(ypage-r_pr(t)*0.9)
        return (1-wmix)*air+wmix*pr
    def radius(t): return (1-wmix)*r_air(t)+wmix*r_pr(t)
    hp=[];hn=[]; ts=np.linspace(0,1,int(hl*9))
    sp=np.array([spine(t) for t in ts]); tg=np.gradient(sp,axis=0); tg/=np.linalg.norm(tg,axis=1,keepdims=True)+1e-9
    for i,t in enumerate(ts):
        r=max(radius(t),0.05); n=int(max(10,min(110,round(2*math.pi*r/0.22))))
        T_=tg[i]; N1=np.cross(T_,np.array([0,0,1.0])); 
        if np.linalg.norm(N1)<1e-3: N1=np.array([1.0,0,0])
        N1/=np.linalg.norm(N1); N2=np.cross(T_,N1)
        th=np.linspace(0,2*math.pi,n,endpoint=False); dirs=np.outer(np.cos(th),N1)+np.outer(np.sin(th),N2)
        pts=sp[i]+r*dirs; nr=dirs.copy()
        if wmix>0.12:                               # flat under edge along the page line
            low=pts[:,1]>ypage
            pts[low,1]=ypage; nr[low]=np.array([0,0.5,0.85])
        hp.append(pts);hn.append(nr)
    hp=np.concatenate(hp);hn=np.concatenate(hn)
    layers.append(dict(P=hp,N=hn,kind='ink',S=np.zeros((len(hp),2)),hl=hl,world=True))
    if press>0.3:                                   # one or two hairs split off, only at the tail
        pt=spine(0.92); tg_=sp[-1]-sp[-6]; tg_/=np.linalg.norm(tg_)+1e-9
        hh=[]
        for sgn,ln in ((1,4.5),(-1,3.2)):
            dirv=tg_+np.array([0,0.25*sgn,0]); dirv/=np.linalg.norm(dirv)
            for u_ in np.arange(0,ln,0.12): hh.append(pt+dirv*u_+np.array([0,0.4*sgn*u_/ln,0]))
        hh=np.array(hh); layers.append(dict(P=hh,N=np.tile(np.array([[0,0,1.0]]),(len(hh),1)),kind='hair',S=np.zeros((len(hh),2)),hl=hl,world=True))
    cord=[]
    for a_ in np.linspace(0,2*math.pi,260,endpoint=False):
        cord.append([4.2*math.sin(a_)*0.9, 1.0-(1.0-math.cos(a_))*4.6, 1.0*math.sin(2*a_)])
    cord=np.array(cord); layers.append(dict(P=cord,N=np.tile(np.array([[0,0,1.0]]),(len(cord),1)),kind='cord',S=np.zeros((len(cord),2))))
    Hs,Ws=H*SS,W*SS
    col=np.zeros((Hs,Ws,3),np.uint8); alpha=np.zeros((Hs,Ws),bool)
    allp=[];alln=[];allk=[];alls=[]
    kid={'wood':0,'brass':1,'ink':2,'cord':3,'hair':4}
    for L in layers:
        P,N,kind=L['P'],L['N'],L['kind']
        if L.get('world'): wp=P.copy(); wnn=N
        else: wp=P@R.T; wnn=N@R.T
        allp.append(wp);alln.append(wnn);allk.append(np.full(len(P),kid[kind]));alls.append(L['S'] if L['S'].ndim==2 else np.zeros((len(P),2)))
    wp=np.concatenate(allp);wn=np.concatenate(alln);wk=np.concatenate(allk);ws=np.concatenate(alls)
    # the anchor: the tip in the air, sliding to the centre of the fan on the page as the brush is pressed (continuous)
    tip_air=spine_air_end=Fw+dw*hl+np.array([bend[0]*BEND_K,bend[1]*BEND_K,0])
    contact=spine(0.5) if wmix>0 else tip_air
    tipw=(1-wmix)*tip_air+wmix*spine(0.5)
    sc=1.0+persp*(wp[:,2]/60.0); tsc=1.0+persp*tipw[2]/60.0
    sx=wp[:,0]*sc-tipw[0]*tsc+tipxy[0]; sy=wp[:,1]*sc-tipw[1]*tsc+tipxy[1]
    # keep only the faces turned towards the viewer (no see-through speckle)
    vis=(wk>=3)|(wn[:,2]>-0.02)
    # shading
    I=np.clip(wn@LIGHT,0,1)
    ref=2*(wn@LIGHT)[:,None]*wn-LIGHT; spec=np.clip(ref[:,2],0,1)**22
    rimL=np.array([0.75,0.30,0.35]); rimL/=np.linalg.norm(rimL); rim=np.clip(wn@rimL,0,1)
    mnx,mxx,mny,mxy=sx[vis].min(),sx[vis].max(),sy[vis].min(),sy[vis].max(); ox=oy=0.0
    if mnx<4: ox=4-mnx
    if mxx+ox>W-4: ox=W-4-mxx
    if mny<4: oy=4-mny
    if mxy+oy>H-4: oy=H-4-mxy
    sx=sx+ox; sy=sy+oy; tipxy=(tipxy[0]+ox,tipxy[1]+oy)
    X=np.round(sx*SS).astype(int); Y=np.round(sy*SS).astype(int)
    ok=(X>=4)&(X<Ws-5)&(Y>=4)&(Y<Hs-5)&vis
    idx=np.nonzero(ok)[0]; idx=idx[np.argsort(wp[idx,2])]
    def colours(idx_):
        k=wk[idx_]; I_=I[idx_]; sp=spec[idx_]; rm=rim[idx_]; sS=ws[idx_]
        cols=np.zeros((len(idx_),3),np.uint8)
        m=k==0   # bamboo, a dark red lacquer band near the top and a thin spiral that turns round the handle (the roll becomes readable)
        lv=np.minimum(3,(I_[m]*4.2).astype(int)); c=np.array(WOOD)[lv]
        s_=sS[m,0]; th_=sS[m,1]
        band=(s_>9)&(s_<21); dphi=(th_-0.55*s_+math.pi)%(2*math.pi)-math.pi; spiral=(np.abs(dphi)<0.30)&(s_>24)
        rr=np.array(RED)[np.minimum(3,lv+1)]; c[band|spiral]=rr[band|spiral]; cols[m]=c
        m=k==1; lv=np.minimum(3,(I_[m]*4.2).astype(int)); cols[m]=np.array(BRASS)[lv]
        m=k==3; lv=np.minimum(3,(I_[m]*4.2).astype(int)); cols[m]=np.array(CORD)[lv]
        m=k==4; cols[m]=INK[1]
        m=k==2   # the wet bristles: three or four flat tones and two long highlights, no dither
        lv=np.where(I_[m]>0.80,2,np.where(I_[m]>0.42,1,0)); c=np.array(INK)[1+lv]
        c=np.where((sp[m]>0.50)[:,None],np.array(INK[4]),c)               # main wet highlight
        c=np.where(((rm[m]>0.93)&(sp[m]<=0.50))[:,None],np.array(INK[3]),c) # a thinner rim highlight on the far side
        cols[m]=c
        return cols
    for dx in (-1,0,1):
        for dy in (-1,0,1):
            # the cord is drawn thicker (2 px): extra offsets
            xi=X[idx]+dx; yi=Y[idx]+dy
            cols=colours(idx)
            col[yi,xi]=cols; alpha[yi,xi]=True
    cidx=idx[wk[idx]==3]
    for dx in range(-3,4):
        for dy in range(-3,4):
            if dx*dx+dy*dy>9: continue
            xi=X[cidx]+dx; yi=Y[cidx]+dy; cols=colours(cidx)
            col[yi,xi]=cols; alpha[yi,xi]=True
    b=col.reshape(H,SS,W,SS,3).transpose(0,2,1,3,4).reshape(H,W,SS*SS,3); ab=alpha.reshape(H,SS,W,SS).transpose(0,2,1,3).reshape(H,W,SS*SS)
    out=np.zeros((H,W,4),np.uint8); cov=ab.sum(2)
    for y,x in zip(*np.nonzero(cov*2>=SS*SS)):
        px=b[y,x][ab[y,x]]
        v,c=np.unique(px,axis=0,return_counts=True); out[y,x,:3]=v[c.argmax()]; out[y,x,3]=255
    al=out[...,3]>0; ring=ndi.binary_dilation(al,structure=ndi.generate_binary_structure(2,1))&~al
    out[ring,:3]=EDGE; out[ring,3]=255
    return out,(float(tipxy[0]),float(tipxy[1]))
if __name__=='__main__':
    os.makedirs(O,exist_ok=True)
    tests=[(-10,72,0,(0,0),0,0.36),(8,5,20,(-0.25,0),1.0,0.05),(22,10,100,(-0.6,0),0.5,0.05),(-26,-6,260,(0.25,-0.1),0,0.08)]
    ims=[]
    for t in tests:
        im,tip=render(t[0],t[1],t[2],t[3],t[4],t[5]); ims.append(im)
    S=2; strip=Image.new('RGBA',(W*S*len(ims),H*S),(24,22,32,255))
    for i,a in enumerate(ims): strip.alpha_composite(Image.fromarray(a).resize((W*S,H*S),Image.NEAREST),(i*W*S,0))
    strip.convert('RGB').save('/tmp/b3d.png'); print('ok')
