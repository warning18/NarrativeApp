import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantS as S
from scipy import ndimage as ndi
G=S.G
HERE=os.path.dirname(os.path.abspath(__file__))
OUT=os.path.join(HERE,'../handoff/giant-shroud/'); os.makedirs(OUT,exist_ok=True)
G.LEDGE_Y=258; G.BASE=S.BASE.copy(); G.MASK=S.MASK.copy(); G.HEADM=S.HEADM.copy()
def plate_of(img):
    hole=G.MASK.copy(); hole[238:]=False
    ys,xs=ndi.distance_transform_edt(hole,return_distances=False,return_indices=True)
    pl=img.copy(); pl[hole]=img[ys[hole],xs[hole]]; return pl
G.plate_of=plate_of; G.PLATE=plate_of(G.BASE)
G.BOUNDS=[G.calm_row(125,140),G.calm_row(170,185),G.calm_row(205,220),G.calm_row(235,250)]
def tor(fi):
    im=G.BASE.copy()
    for y in range(94,103):
        m=G.HEADM[y]; im[y][m]=im[104][m]
    return im
G.torso_source=tor; G.frame_with_chains=lambda fi:G.BASE.copy()
STILL=G.BASE.copy()
T=14.0;STEP=0.1
def frame(t):
    t=t%T
    p=(t/7.0)%1; b=G.sm(p); hb=G.sm(p-.14)
    out=G.render(dict(ty=-1.4*b,hy=-1.4*hb),0)
    # the ragged hem moves: rows 216..238, x 70..106, sideways in whole pixels, slow (5 s)
    sway=np.sin(2*np.pi*t/5.0)
    new=out.copy()
    for y in range(216,239):
        dx=int(np.floor(1.6*sway*(y-214)/24+.5))
        if not dx: continue
        for x in range(70,106):
            if G.MASK[y,x]:
                xx=x+dx
                if 70<=xx<106: new[y,xx]=out[y,x]
        for x in range(70,106):               # uncovered body pixels show the plate behind (stairs)
            if G.MASK[y,x] and not (70<=x-dx<106 and G.MASK[y,x-dx]): new[y,x]=G.PLATE[y,x]
    return new
if __name__=='__main__':
    uniq={};seq=[]
    for i in range(int(T/STEP)):
        im=frame(i*STEP);h=hashlib.md5(im.tobytes()).hexdigest()
        if h not in uniq:
            uniq[h]=len(uniq);Image.fromarray(im).convert('RGB').save(OUT+f'shroud_f{uniq[h]:02d}.png')
        seq.append(uniq[h])
    json.dump({'loop_ms':int(T*1000),'step_ms':100,'size':[180,320],'frames':len(uniq),'sequence':seq},open(OUT+'timing.json','w'))
    fr=[Image.fromarray(np.kron(frame(i*STEP),np.ones((2,2,1),np.uint8))[...,:3]) for i in range(int(T/STEP))]
    fr[0].save(OUT+'banner_shroud_breath_360x640.gif',save_all=True,append_images=fr[1:],duration=100,loop=0,optimize=True)
    outside=~ndi.binary_dilation(G.MASK,iterations=1); chg=0;rim=0;led=0
    for i in range(int(T/STEP)):
        d=(frame(i*STEP)[...,:3]!=STILL[...,:3]).any(2)
        chg=max(chg,(d&outside).sum()); rim=max(rim,(d&~G.MASK).sum()); led=max(led,d[258:].sum())
    print(len(uniq),'unique frames; outside outline(+1px) changed:',chg,'; plate incl. rim max:',rim,'; ledge:',led,'; rest==still:',(frame(0.0)[...,:3]==STILL[...,:3]).all())
