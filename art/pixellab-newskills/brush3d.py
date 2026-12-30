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
LEN_H=96.0; LEN_F=5.0; LEN_HEAD=48.0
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
        pts.append(np.stack([x,y,z],1)); nrm.append(nn); ids.append(np.full(n,s))
    return np.concatenate(pts),np.concatenate(nrm),np.concatenate(ids)
def head_profile(t,press):
    t=min(1.0,max(0.0,t))
    base=6.2*math.sin(min(1.0,t/0.32)*math.pi/2)*(1-max(0,(t-0.32))/0.68)**0.95+0.35
    splay=1.0+0.65*press*(t>0.25)*math.sin(min(1.0,max(0.0,(t-0.25)/0.5))*math.pi)
    return base*splay
def render(phi,theta,roll,bend=(0.0,0.0),press=0.0,persp=0.0,tipxy=(64,150)):
    R=rot(phi,theta,roll)
    layers=[]
    # handle: bamboo with nodes and a slight taper
    def rh(s):
        r=2.2+0.5*(s/LEN_H)
        for n in (0.22,0.5,0.78):
            r+=0.55*math.exp(-((s/LEN_H-n)*LEN_H/1.2)**2)
        return r
    P,N,S=lathe(3.0,LEN_H,rh,0.2,None); layers.append((P,N,'wood'))
    # ferrule
    P,N,S=lathe(LEN_H,LEN_H+LEN_F,lambda s:3.1-0.3*abs((s-LEN_H)/LEN_F-0.5),0.15,None); layers.append((P,N,'brass'))
    # head: a pointed teardrop; length shrinks a little when pressed
    hl=LEN_HEAD*(1-0.22*press)
    P,N,S=lathe(LEN_H+LEN_F,LEN_H+LEN_F+hl,lambda s:head_profile((s-LEN_H-LEN_F)/hl,press),0.12,None); layers.append((P,N,'ink',S,hl))
    # the loop: a thin cord ring hanging from the top end, in the plane that follows the roll
    # cord: a small teardrop loop hanging from a knot at the top (local), lying in the plane x-y rotated by the roll via R
    cord=[]
    for a in np.linspace(0,2*math.pi,160,endpoint=False):
        cord.append([4.0*math.sin(a)*0.8, -1.0-(1.0-math.cos(a))*4.2, 0.9*math.sin(2*a)])
    cord=np.array(cord); layers.append((cord,np.tile(np.array([[0,0,1.0]]),(len(cord),1)),'cord'))
    # draw into a supersampled buffer
    Hs,Ws=H*SS,W*SS
    col=np.zeros((Hs,Ws,3),np.uint8); alpha=np.zeros((Hs,Ws),bool); zb=np.full((Hs,Ws),-1e9)
    allp=[];alln=[];allk=[];alls=[]
    # first pass: the tip's position (local) for the head's end, to anchor the sprite
    tip_local=np.array([0,LEN_H+LEN_F+hl,0.0])
    for L in layers:
        P,N,kind=L[0],L[1],L[2]
        bendw=np.zeros_like(P)
        if kind=='ink':
            t=np.clip((P[:,1]-LEN_H-LEN_F)/L[4],0,1)
            wp=P@R.T
            wp[:,0]+=bend[0]*14.0*t**2; wp[:,1]+=bend[1]*14.0*t**2         # world displacement: the head drags / springs
        else:
            wp=P@R.T
        wn=N@R.T
        allp.append(wp);alln.append(wn);allk.append(np.full(len(P),{'wood':0,'brass':1,'ink':2,'cord':3}[kind]))
    wp=np.concatenate(allp);wn=np.concatenate(alln);wk=np.concatenate(allk)
    tipw=tip_local@R.T+np.array([bend[0]*14.0,bend[1]*14.0,0])
    sc=1.0+persp*(wp[:,2]/60.0)
    sx=(wp[:,0]*sc-(tipw[0]*(1.0+persp*tipw[2]/60.0)))+tipxy[0]; sy=(wp[:,1]*sc-(tipw[1]*(1.0+persp*tipw[2]/60.0)))+tipxy[1]
    I=np.clip(wn@LIGHT,0,1)
    # specular for the wet ink
    ref=2*(wn@LIGHT)[:,None]*wn-LIGHT; spec=np.clip(ref[:,2],0,1)**18
    order=np.argsort(wp[:,2])
    for i in order:
        pass
    mnx,mxx,mny,mxy=sx.min(),sx.max(),sy.min(),sy.max(); ox=oy=0.0
    if mnx<4: ox=4-mnx
    if mxx+ox>W-4: ox=W-4-mxx
    if mny<4: oy=4-mny
    if mxy+oy>H-4: oy=H-4-mxy
    sx=sx+ox; sy=sy+oy; tipxy=(tipxy[0]+ox,tipxy[1]+oy)
    X=np.round(sx*SS).astype(int); Y=np.round(sy*SS).astype(int)
    ok=(X>=0)&(X<Ws-2)&(Y>=0)&(Y<Hs-2)
    idx=np.nonzero(ok)[0]; idx=idx[np.argsort(wp[idx,2])]
    for dx in (0,1,2):
        for dy in (0,1,2):
            xi=X[idx]+dx; yi=Y[idx]+dy
            I_=I[idx]; k=wk[idx]; sp=spec[idx]
            cols=np.zeros((len(idx),3),np.uint8)
            for kk,ramp in ((0,WOOD),(1,BRASS),(3,CORD)):
                m=k==kk; lv=np.minimum(3,(I_[m]*4.2).astype(int)); cols[m]=np.array(ramp)[lv]
            m=k==2; lv=np.minimum(2,(I_[m]*2.3).astype(int)); c=np.array(INK)[1+lv]
            c[sp[m]>0.62]=INK[4]; cols[m]=c
            col[yi,xi]=cols; alpha[yi,xi]=True
    # reduce to the pixel grid by majority colour, opaque if half covered
    b=col.reshape(H,SS,W,SS,3).transpose(0,2,1,3,4).reshape(H,W,SS*SS,3); ab=alpha.reshape(H,SS,W,SS).transpose(0,2,1,3).reshape(H,W,SS*SS)
    out=np.zeros((H,W,4),np.uint8)
    cov=ab.sum(2)
    for y,x in zip(*np.nonzero(cov*2>=SS*SS)):
        px=b[y,x][ab[y,x]]
        v,c=np.unique(px,axis=0,return_counts=True); out[y,x,:3]=v[c.argmax()]; out[y,x,3]=255
    al=out[...,3]>0; ring=ndi.binary_dilation(al,structure=ndi.generate_binary_structure(2,1))&~al
    out[ring,:3]=EDGE; out[ring,3]=255
    tip=(float(tipxy[0]),float(tipxy[1]))
    return out,tip
if __name__=='__main__':
    os.makedirs(O,exist_ok=True)
    tests=[(-10,55,0,(0,0),0,0.5),(0,8,0,(0,0),0,0.2),(8,8,20,(-0.2,0),1.0,0.2),(24,14,110,(-0.6,0),0.5,0.2)]
    ims=[]
    for t in tests:
        im,tip=render(t[0],t[1],t[2],t[3],t[4],t[5]); ims.append(im)
    S=2; strip=Image.new('RGBA',(W*S*len(ims),H*S),(24,22,32,255))
    for i,a in enumerate(ims): strip.alpha_composite(Image.fromarray(a).resize((W*S,H*S),Image.NEAREST),(i*W*S,0))
    strip.convert('RGB').save('/tmp/b3d.png'); print('ok')
