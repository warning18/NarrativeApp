import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantT as T_, standT as S
from scipy import ndimage as ndi
G=T_.G
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../handoff/giant-titan-b/anim/'); os.makedirs(OUT,exist_ok=True)
STILL=S.belt(S.v1())                                  # frame 0 base (still)
# the glow layers follow the same mirror; the belt/loincloth area has none
CR=S.v1(src=T_.CR); CRB=S.v1(src=T_.CRB)
for L in (CR,CRB):
    L[166:,40:140]=0
    L[:, :]=np.where(L[...,3:4]>0,L,0)
def variant(level):
    im=STILL.copy(); m=CR[...,3]>0; im[m]=CR[m]
    a=.15+.85*level/4.0; g=CRB[...,3]>0
    im[g,:3]=(im[g,:3]*(1-a)+CRB[g,:3]*a).round().astype(np.uint8)
    return im
REST=variant(0)
mask=T_.mask_of(STILL)
T_.setup(REST,mask)
T=14.0;STEP=0.1
CROWN_ROWS=24
def frame(t):
    t=t%T; p=(t/7.0)%1; b=G.sm(p)
    G.BASE=variant(int(round(4*b)))
    A=G.render(dict(ty=-1.4*b,hy=-1.4*G.bump(p,.14,1.0)),0)
    B=G.render(dict(ty=-1.4*b,hy=-1.4*G.bump(p,.28,1.0)),0)      # the crown's roots follow later
    A[:CROWN_ROWS]=B[:CROWN_ROWS]
    return A
if __name__=='__main__':
    uniq={};seq=[]
    for i in range(int(T/STEP)):
        im=frame(i*STEP);h=hashlib.md5(im.tobytes()).hexdigest()
        if h not in uniq:
            uniq[h]=len(uniq);Image.fromarray(im).convert('RGB').save(OUT+f'titan_b_f{uniq[h]:02d}.png')
        seq.append(uniq[h])
    json.dump({'loop_ms':int(T*1000),'step_ms':100,'size':[180,320],'frames':len(uniq),'sequence':seq,'frame0_is_the_still_with_rest_glow':True},open(OUT+'timing.json','w'))
    fr=[Image.fromarray(np.kron(frame(i*STEP),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
    fr[0].save(OUT+'titan_b_standing_breath_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    ref=frame(0.0); outside=~ndi.binary_dilation(G.MASK,iterations=1); chg=0;rim=0
    for i in range(int(T/STEP)):
        d=(frame(i*STEP)[...,:3]!=ref[...,:3]).any(2); chg=max(chg,(d&outside).sum()); rim=max(rim,(d&~G.MASK).sum())
    print(len(uniq),'unique frames; outside outline(+1px) changed:',chg,'; plate incl. rim max:',rim,'; frame0==rest picture:',(ref[...,:3]==REST[...,:3]).all())
