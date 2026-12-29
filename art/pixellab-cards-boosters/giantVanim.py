import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantV as V
from scipy import ndimage as ndi
G=V.G
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../handoff/giant-void-sovereign/'); os.makedirs(OUT,exist_ok=True)
G.LEDGE_Y=228; G.BASE=V.REF.copy(); G.MASK=V.MASK.copy(); G.HEADM=V.HEADM.copy()
def plate_of(img):
    hole=G.MASK.copy(); hole[:,:]&=True
    ys,xs=ndi.distance_transform_edt(hole,return_distances=False,return_indices=True)
    pl=img.copy(); pl[hole]=img[ys[hole],xs[hole]]; return pl
G.plate_of=plate_of; G.PLATE=plate_of(G.BASE)
G.BOUNDS=[135,165,190,210]
def weight(y):
    if y>=228: return 0.0
    ws=[1.0,.75,.5,.25,.1]; return ws[sum(y>=b for b in G.BOUNDS)]
G.weight=weight
def tor(fi):
    im=G.BASE.copy()
    for y in range(52,60):
        m=G.HEADM[y]; im[y][m]=im[61][m]
    return im
G.torso_source=tor; G.frame_with_chains=lambda fi:G.BASE.copy()
STILL=V.REF.copy()
T=14.0;STEP=0.1
def frame(t):
    t=t%T; p=(t/7.0)%1; b=G.sm(p); hb=G.sm(p-.14)
    G.BASE=V.variant(int(round(4+4*(b-.5)*1.0)))        # the stairs' glow follows the breath (4 +- 2)
    return G.render(dict(ty=-1.4*b,hy=-1.4*hb),0)
if __name__=='__main__':
    uniq={};seq=[]
    for i in range(int(T/STEP)):
        im=frame(i*STEP);h=hashlib.md5(im.tobytes()).hexdigest()
        if h not in uniq:
            uniq[h]=len(uniq);Image.fromarray(im).convert('RGB').save(OUT+f'void_f{uniq[h]:02d}.png')
        seq.append(uniq[h])
    json.dump({'loop_ms':int(T*1000),'step_ms':100,'size':[180,320],'frames':len(uniq),'sequence':seq},open(OUT+'timing.json','w'))
    fr=[Image.fromarray(np.kron(frame(i*STEP),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
    fr[0].save(OUT+'void_sovereign_breath_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    ref=frame(0.0); outside=~ndi.binary_dilation(G.MASK,iterations=1); chg=0;rim=0
    for i in range(int(T/STEP)):
        f=frame(i*STEP); d=(f[...,:3]!=ref[...,:3]).any(2)
        chg=max(chg,(d&outside).sum()); rim=max(rim,(d&~G.MASK).sum())
    print(len(uniq),'unique frames; outside outline(+1px) changed:',chg,'; plate incl. rim max:',rim)
