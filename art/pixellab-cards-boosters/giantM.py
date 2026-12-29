"""Claimant Morrow (statue): a stone head at rest; small moves only: the eye's glow breathes, sand trickles in the crack. Everything else pixel for pixel still."""
import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
C='/tmp/fp/assets/visuals/colossus/'
def rgba(n): return np.array(Image.open(C+n).convert('RGBA'))
BASE=rgba('crumb_base.png'); EYE=rgba('crumb_eye_lit.png'); TR=rgba('crumb_trickle_4f.png'); TRF=[TR[:,i*180:(i+1)*180] for i in range(4)]
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../handoff/giant-morrow/'); os.makedirs(OUT,exist_ok=True)
T=12.0;STEP=0.1
from scipy import ndimage as ndi
rng=np.random.RandomState(7)
SAND=[(214,140,110),(170,98,82),(122,66,64)]
# grains: (spawn time, x0, speed px/s, tone, size)  irregular gaps
GR=[]; t0=0.3
while t0<T-0.5:
    GR.append((t0,int(rng.choice([108,109,109,110])),float(rng.uniform(10,14)),int(rng.choice([0,0,1,1,2])),int(rng.choice([1,1,1,2]))))
    t0+=float(rng.uniform(0.6,2.2))
Y0,Y1=95,159                                           # from the crack to the beard
EYEBOX=EYE[...,3]>0
RING=ndi.binary_dilation(EYEBOX,iterations=1)&~EYEBOX
def over(d,s): return np.where(s[...,3:4]>0,s,d)
def frame(t):
    t=t%T
    b=.5-.5*np.cos(2*np.pi*t/6.0); a=.3+.7*b; a=round(a*8)/8
    im=BASE.copy()
    heap=[]
    for (ts,x0,v,tone,size) in GR:
        for k in (0,1):                                 # wrap around the loop
            dt=t-ts+k*T
            if dt<0: continue
            y=Y0+v*dt
            if y>=Y1: 
                if dt<(Y1-Y0)/v+5.0: heap.append((x0,tone,dt-(Y1-Y0)/v))
                continue
            drift=int(np.floor(1.5*np.sin(dt*1.3+x0)+.5))   # 1-2 px sideways, slow
            yy=int(y); xx=x0+drift
            for j in range(size): im[yy+j,xx,:3]=SAND[tone]; im[yy+j,xx,3]=255
    # a small heap on the beard, fading: grains that landed in the last 5 s
    for (x0,tone,age) in sorted(heap,key=lambda h:h[2])[:6]:
        lvl=min(2,int(age/1.7)); cx=x0-1+(int(age*7)%3)
        im[Y1+1,cx,:3]=SAND[min(2,tone+lvl)]; im[Y1+1,cx,3]=255
    m=EYEBOX
    im[m,:3]=(im[m,:3]*(1-a)+EYE[m,:3]*a).round().astype(np.uint8)
    im[RING,:3]=(im[RING,:3]*(1-.4*a)+EYE[EYEBOX][:,:3].mean(0)*.4*a).round().astype(np.uint8)   # a touch wider
    return im
if __name__=='__main__':
    uniq={};seq=[]
    for i in range(int(T/STEP)):
        im=frame(i*STEP);h=hashlib.md5(im.tobytes()).hexdigest()
        if h not in uniq:
            uniq[h]=len(uniq);Image.fromarray(im).convert('RGB').save(OUT+f'morrow_f{uniq[h]:02d}.png')
        seq.append(uniq[h])
    json.dump({'loop_ms':int(T*1000),'step_ms':100,'size':[180,320],'frames':len(uniq),'sequence':seq},open(OUT+'timing.json','w'))
    fr=[Image.fromarray(np.kron(frame(i*STEP),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
    fr[0].save(OUT+'claimant_morrow_small_moves_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    ref=BASE[...,:3]; ch=np.zeros(BASE.shape[:2],bool)
    for i in range(int(T/STEP)): ch|=(frame(i*STEP)[...,:3]!=ref).any(2)
    ys,xs=np.nonzero(ch)
    box=np.zeros_like(ch); box[93:164,105:114]=True; box[91:104,49:63]=True
    print(len(uniq),'unique frames; pixels ever changed:',ch.sum(),'bbox',xs.min(),xs.max(),ys.min(),ys.max(),'; outside the trickle column and the eye:',(ch&~box).sum())
