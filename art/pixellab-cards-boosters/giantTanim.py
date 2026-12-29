import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantT as T_
from scipy import ndimage as ndi
G=T_.G
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../handoff/giant-titan-a/'); os.makedirs(OUT,exist_ok=True)
T_.setup(T_.variant(T_.BASE,0),T_.MASK)
T=14.0;STEP=0.1
def frame(t):
    t=t%T; p=(t/7.0)%1; b=G.sm(p); hb=G.sm(p-.14)
    G.BASE=T_.variant(T_.BASE,int(round(4*b)))          # the cracks' glow follows the breath
    return G.render(dict(ty=-1.4*b,hy=-1.4*hb),0)
if __name__=='__main__':
    uniq={};seq=[]
    for i in range(int(T/STEP)):
        im=frame(i*STEP);h=hashlib.md5(im.tobytes()).hexdigest()
        if h not in uniq:
            uniq[h]=len(uniq);Image.fromarray(im).convert('RGB').save(OUT+f'titan_a_f{uniq[h]:02d}.png')
        seq.append(uniq[h])
    json.dump({'loop_ms':int(T*1000),'step_ms':100,'size':[180,320],'frames':len(uniq),'sequence':seq},open(OUT+'timing.json','w'))
    fr=[Image.fromarray(np.kron(frame(i*STEP),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
    fr[0].save(OUT+'titan_a_present_pose_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    ref=frame(0.0); outside=~ndi.binary_dilation(G.MASK,iterations=1); chg=0;rim=0
    for i in range(int(T/STEP)):
        d=(frame(i*STEP)[...,:3]!=ref[...,:3]).any(2); chg=max(chg,(d&outside).sum()); rim=max(rim,(d&~G.MASK).sum())
    print(len(uniq),'unique frames; outside outline(+1px) changed:',chg,'; plate incl. rim max:',rim)
