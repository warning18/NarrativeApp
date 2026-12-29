"""Standing Blank Judge: still animation (slow breath of shoulders and robe 1 px, one chain, long pauses; the plate never moves)."""
import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantJ as G
HERE=os.path.dirname(os.path.abspath(__file__))
OUT=os.path.join(HERE,'../handoff/giant-judge-standing/anim/'); os.makedirs(OUT,exist_ok=True)
STAND=np.array(Image.open(os.path.join(HERE,'../handoff/giant-judge-standing/judge_standing_free_v3_180x320.png')).convert('RGBA'))
G.BASE=STAND.copy()
G.PLATE=None
# the body's outline in the standing picture (hand-traced; the wall left of the arms, x<8 and x>171, is plate and never moves)
Lp=[(50,80),(42,82),(33,86),(30,90),(30,125),(24,131),(19,139),(15,146),(11,153),(9,162),(8,172),(8,258)]
Rp=[(179-x,y) for x,y in Lp]
top_r=[(88,31),(96,31),(104,34),(109,40),(113,48),(117,58),(122,68),(126,76),(129,80)]
top_l=[(54,72),(58,64),(62,56),(66,48),(72,41),(80,34)]
pts=top_r+list(reversed(Lp[:0]))+[(179-x,y) for x,y in Lp[1:]][::1]+[(171,319),(8,319)]+Lp[::-1][:-1]+top_l
im=G.Image.new('L',(180,320),0); G.ImageDraw.Draw(im).polygon(pts,fill=255)
M=np.array(im)>0
up=G.ndi.binary_dilation(M,iterations=2); M[:110]=up[:110]|M[:110]
# the pale wall seen between arm and robe is plate, not body: it stays
S_=STAND.astype(int); pale=(S_[...,:3].sum(2)>=250)&(S_[...,1]>S_[...,0]+25); pale[:140]=False; pale[258:]=False
lab,n=G.ndi.label(pale); gap=np.zeros_like(pale)
for l in range(1,n+1):
    if (lab==l).sum()>=40: gap|=lab==l
M&=~gap
G.MASK=M; G.HEADM=G.HEADM&M
def plate_of(img):
    hole=G.MASK.copy(); hole[238:]=False
    ys,xs=G.ndi.distance_transform_edt(hole,return_distances=False,return_indices=True)
    pl=img.copy(); pl[hole]=img[ys[hole],xs[hole]]; return pl
G.plate_of=plate_of
G.frame_with_chains=lambda fi:G.BASE.copy()
G.PLATE=G.plate_of(G.BASE)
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
    outside=~G.ndi.binary_dilation(G.MASK,iterations=1)
    mx=max(((frame(i*STEP)[...,:3]!=STAND[...,:3]).any(2)&outside).sum() for i in range(int(T/STEP)))
    print('whole picture, outside the outline (+1 px):',mx,'px ever changed; outline px',int(G.MASK.sum()))
    led=max((frame(i*STEP)[258:,:,:3]!=STAND[258:,:,:3]).any(2).sum() for i in range(int(T/STEP)))
    print(len(uniq),'unique frames; ledge px changed:',led,'; rest==still:',(frame(11.0)[...,:3]==STAND[...,:3]).all())
