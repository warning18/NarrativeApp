import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantL as L
G=L.G
L.setup()
HERE=os.path.dirname(os.path.abspath(__file__))
OUT=os.path.join(HERE,'../handoff/giant-lantern/'); os.makedirs(OUT,exist_ok=True)
REFSTILL=L.variant(0,0)
T=12.6;STEP=0.1
def sm01(p): return G.sm(p)
def frame(t):
    t=t%T
    p=(t/6.3)%1; b=G.sm(p)                 # one breath per 6.3 s, 1 px
    hb=G.sm(p-.14)                          # head follows late
    f=int(t/0.7)%6                          # the cage flame, 0.7 s a step
    lvl=int(round(4*b))                     # the robe lanterns' glow follows the breath
    G.BASE=L.variant(f,lvl)
    return G.render(dict(ty=-1.4*b,hy=-1.4*hb),0)
if __name__=='__main__':
    uniq={};seq=[]
    for i in range(int(T/STEP)):
        im=frame(i*STEP);h=hashlib.md5(im.tobytes()).hexdigest()
        if h not in uniq:
            uniq[h]=len(uniq);Image.fromarray(im).convert('RGB').save(OUT+f'lantern_f{uniq[h]:02d}.png')
        seq.append(uniq[h])
    json.dump({'loop_ms':int(T*1000),'step_ms':100,'size':[180,320],'frames':len(uniq),'sequence':seq},open(OUT+'timing.json','w'))
    fr=[Image.fromarray(np.kron(frame(i*STEP),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
    fr[0].save(OUT+'lantern_giant_breath_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    # background proof: every pixel outside the body outline (+1 px) equals the rest picture, on every step
    still=frame(0.0)
    outside=~G.ndi.binary_dilation(G.MASK,iterations=1)
    chg=0;rim=0;led=0
    for i in range(int(T/STEP)):
        d=(frame(i*STEP)[...,:3]!=still[...,:3]).any(2)
        chg=max(chg,(d&outside).sum()); rim=max(rim,(d&~G.MASK).sum()); led=max(led,d[258:].sum())
    print(len(uniq),'unique frames; outside the outline(+1px) changed:',chg,'; plate incl. rim max:',rim,'; ledge rows>=258:',led)
