"""Standing Blank Judge: still animation (slow breath of shoulders and robe 1 px, one chain, long pauses; the plate never moves)."""
import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantJ as G
HERE=os.path.dirname(os.path.abspath(__file__))
OUT=os.path.join(HERE,'../handoff/giant-judge-standing/anim/'); os.makedirs(OUT,exist_ok=True)
STAND=np.array(Image.open(os.path.join(HERE,'../handoff/giant-judge-standing/judge_standing_free_v3_180x320.png')).convert('RGBA'))
G.BASE=STAND.copy()
M=G.MASK.copy(); M[:,:90]=G.MASK[:,::-1][:,:90]; G.MASK=M
G.PLATE=G.plate_of(G.BASE); G.frame_with_chains=lambda fi:G.BASE.copy()
T=24.0;STEP=0.1
def breath(t):
    p=t%12
    return G.bump(p,0.0,7.0)           # one slow breath in 7 s, then 5 s of stillness
def params(t):
    b=breath(t)
    return dict(ty=-1.4*b, hy=-1.4*G.bump((t%12)-0.9,0.0,6.1) if (t%12)>=0.9 else 0)
def chain_shift(t):
    for a in (4.0,16.0):
        if a<=t<a+3.2: return int((t-a)/0.8)%2   # the centre chain: its links move one pixel, 0.8 s a step
    return 0
def frame(t):
    t=t%T
    im=G.render(params(t),0).copy()
    s=chain_shift(t)
    if s:
        base=im.copy()
        for y in range(180,256):
            for x in range(88,92): im[y,x]=base[y-1,x]
    return im
if __name__=='__main__':
    uniq={};seq=[]
    for i in range(int(T/STEP)):
        im=frame(i*STEP);h=hashlib.md5(im.tobytes()).hexdigest()
        if h not in uniq:
            uniq[h]=len(uniq);Image.fromarray(im).convert('RGB').save(OUT+f'judge_stand_f{uniq[h]:02d}.png')
        seq.append(uniq[h])
    json.dump({'loop_ms':int(T*1000),'step_ms':int(STEP*1000),'size':[180,320],'frames':len(uniq),'sequence':seq},open(OUT+'timing.json','w'))
    fr=[Image.fromarray(np.kron(frame(i*STEP),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
    fr[0].save(OUT+'judge_standing_breath_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    # checks
    base=G.render({},0)[...,:3]; far=~G.ndi.binary_dilation(G.MASK,iterations=5); far[160:]=False
    mx=max(((frame(i*STEP)[...,:3]!=STAND[...,:3]).any(2)&far).sum() for i in range(int(T/STEP)))
    led=max((frame(i*STEP)[258:,:,:3]!=STAND[258:,:,:3]).any(2).sum() for i in range(int(T/STEP)))
    print(len(uniq),'unique frames; plate px changed:',mx,'; ledge px changed:',led,'; rest==still:',(frame(11.0)[...,:3]==STAND[...,:3]).all())
