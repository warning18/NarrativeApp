"""Round 6: the pillar's coil made of FIRE (tongues along its upper edge, ragged lower edge, licks at the turns, dark-red flames behind, embers), column with a soft vertical shimmer. By hand."""
import numpy as np, os, math
from PIL import Image
O='art/handoff/new-skills/'
def sv(a,p): os.makedirs(os.path.dirname(p),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(p)
def hsh(x,y,s=0): return ((x*73856093)^(y*19349663)^(s*83492791))%1000/1000.0
WH=(255,246,224);GY=(255,226,150);BR=(242,193,78);OR=(222,158,65);RD=(207,87,60);DR=(165,48,48);DD=(117,36,56);DK=(75,28,48)
PW,PH=48,80; CX=PW/2.0; COLH=8.5; R_=14.0; T=12
def yc_of(x,front,k):
    u=(x+0.5-CX)/R_
    if abs(u)>1: return None
    th=math.asin(u) if front else math.pi-math.asin(u)
    return ((th/(2*math.pi))*PH + k*10) % PH
def wrap_d(y,yc): d=y-yc; return (d+PH/2)%PH-PH/2
def coil(k,front):
    lay=np.zeros((PH,PW,4),np.uint8)
    for x in range(PW):
        yc=yc_of(x,front,k)
        if yc is None: continue
        u=abs((x+0.5-CX)/R_)
        half=T/2.0*(1.15-0.35*u) if front else T/2.0*0.9
        # tongues along the UPPER edge: height 4..10, they bend up and back (against the climb): lean in x with height
        for y in range(PH):
            d=wrap_d(y,yc)
            # lower edge ragged
            low=half+(hsh(x,int(yc),k+3)-0.5)*2.6
            if -half<=d<=low:
                if front: c=DR if d>low-1.5 else (RD if d>-half+3 else OR)
                else: c=DK if d>low-1.5 else DD
                if front and abs(d)<=1.0: c=BR if hsh(x,y,k)<0.8 else OR     # yellow heart
                lay[y,x]=c+(255,)
        # upper tongues
        for tx in (x,):
            pass
    # tongues: evaluated per column with a lean (x shifted by the height above the edge)
    for x in range(PW):
        yc=yc_of(x,front,k)
        if yc is None: continue
        u=abs((x+0.5-CX)/R_); half=T/2.0*(1.15-0.35*u) if front else T/2.0*0.9
        for lean_h in range(0,11):
            pass
    for x in range(PW):
        for y in range(PH):
            pass
    return lay
def tongues(k,front):
    lay=np.zeros((PH,PW,4),np.uint8)
    for x0 in range(PW):
        yc=yc_of(x0,front,k)
        if yc is None: continue
        u=abs((x0+0.5-CX)/R_); half=T/2.0*(1.15-0.35*u) if front else T/2.0*0.9
        # one tongue per ~3 columns, its height changes frame by frame
        phase=(x0+int(hsh(x0//3,7)*3))%3
        if phase!=0: continue
        h=int(4+6*hsh(x0//3,k*5+int(yc)//7,11))
        if not front: h=max(2,h-3)
        w=3
        for hh in range(1,h+1):
            t=hh/float(h)
            lean=-int(round(hh*0.45))                            # bends back (to the left) as it climbs
            wid=max(1,int(round(w*(1-t))))
            for dx in range(-(wid//2),wid-(wid//2)):
                xx=x0+lean+dx; yy=int(round(yc-half))-hh
                if 0<=xx<PW:
                    yy%=PH
                    if front: c=(RD if t<0.45 else (OR if t<0.85 else BR))
                    else: c=(DD if t<0.6 else DR)
                    lay[yy,xx]=c+(255,)
    return lay
def licks(k,front):
    """at the turns the flames lick outward and up: curved tongues going out ~11 px and rising ~8 px"""
    lay=np.zeros((PH,PW,4),np.uint8)
    for side in (-1,1):
        th=side*math.pi/2
        yc=((th/(2*math.pi))*PH+k*10)%PH
        if not front and False: continue
        for n in range(3):
            L=9+int(3*hsh(n,k,side+3)); rise=6+int(4*hsh(n,k,side+9))
            for s in range(L*3):
                t=s/float(L*3-1)
                x=CX+side*(R_+t*L); y=yc-3+n*2-(t*t)*rise
                r=2.2*(1-t)+0.4
                col=RD if t<0.4 else (OR if t<0.8 else BR)
                if not front: col=DD if t<0.6 else DR
                for dy in range(-2,3):
                    for dx in range(-2,3):
                        if dx*dx+dy*dy<=r*r:
                            xx=int(round(x+dx)); yy=int(round(y+dy))%PH
                            if 0<=xx<PW: lay[yy,xx]=col+(255,)
    return lay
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
def embers(k):
    lay=np.zeros((PH,PW,4),np.uint8)
    for n in range(4):
        x=int(CX-16+hsh(n,1,5)*32); y0=int(hsh(n,2,5)*PH)
        y=(y0-k*10)%PH                                      # rising 10 px a frame
        if abs(x+0.5-CX)<COLH+1: x+= (12 if x>CX else -12)
        if 0<=x<PW: lay[y,x]=(BR if n%2 else OR)+(255,)
    return lay
def comp(d,s): m=s[...,3]>0; d[m]=s[m]
frames=[]
for k in range(8):
    img=np.zeros((PH,PW,4),np.uint8)
    for lay in (coil(k,False),tongues(k,False),licks(k,False)): comp(img,lay)
    comp(img,column(k))
    for lay in (coil(k,True),tongues(k,True),licks(k,True),embers(k)): comp(img,lay)
    frames.append(img)
sv(np.concatenate(frames,1),O+'pillar_of_fire/pillar_fire_spiral3_8f.png')
gf=[]
for k in range(8):
    tile=np.concatenate([frames[k],frames[k]],0)
    bg=Image.new('RGBA',(tile.shape[1]*4+40,tile.shape[0]*4+40),(24,22,32,255)); bg.alpha_composite(Image.fromarray(tile).resize((tile.shape[1]*4,tile.shape[0]*4),Image.NEAREST),(20,20)); gf.append(bg.convert('RGB'))
gf[0].save(O+'pillar_of_fire/pillar_fire_spiral3_x4.gif',save_all=True,append_images=gf[1:],duration=110,loop=0)
print('ok')
