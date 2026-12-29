"""Claimant Morrow (statue): a stone head at rest; small moves only: the eye's glow breathes, sand trickles in the crack. Everything else pixel for pixel still."""
import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
C='/tmp/fp/assets/visuals/colossus/'
def rgba(n): return np.array(Image.open(C+n).convert('RGBA'))
BASE=rgba('crumb_base.png'); EYE=rgba('crumb_eye_lit.png'); TR=rgba('crumb_trickle_4f.png'); TRF=[TR[:,i*180:(i+1)*180] for i in range(4)]
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../handoff/giant-morrow/'); os.makedirs(OUT,exist_ok=True)
T=12.0;STEP=0.1
def over(d,s): return np.where(s[...,3:4]>0,s,d)
def frame(t):
    t=t%T
    b=.5-.5*np.cos(2*np.pi*t/6.0)                      # the eye's glow, 6 s
    a=.3+.7*b; a=round(a*8)/8                           # 8 levels
    im=BASE.copy()
    im=over(im,TRF[int(t/0.9)%4])                       # sand, 0.9 s a step
    m=EYE[...,3]>0
    im[m,:3]=(im[m,:3]*(1-a)+EYE[m,:3]*a).round().astype(np.uint8)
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
    box=np.zeros_like(ch); box[93:164,107:164]=True; box[93:102,51:61]=True
    print(len(uniq),'unique frames; pixels ever changed:',ch.sum(),'bbox',xs.min(),xs.max(),ys.min(),ys.max(),'; outside the two small boxes:',(ch&~box).sum())
