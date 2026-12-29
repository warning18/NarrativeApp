"""Titan (descent_waking_finger). (a) present pose, slow breath + moss glow. Plate (mist, ruins, sky) never moves."""
import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
import giantJ as G
C='/tmp/fp/assets/visuals/colossus/'
def rgba(n): return np.array(Image.open(C+n).convert('RGBA'))
BASE=rgba('titan_base.png'); CR=rgba('titan_cracks_gold.png'); CRB=rgba('titan_cracks_gold_bright.png')
H,W=320,180
def mask_of(B):
    rgb=B[...,:3].astype(int); s=rgb.sum(2); pale=s>=500
    lab,n=ndi.label(pale); sz=ndi.sum(pale,lab,range(1,n+1))
    plate=np.isin(lab,[i+1 for i,v in enumerate(sz) if v>=250 or (v>=40 and np.nonzero(lab==i+1)[0].min()>=195)])
    body=~plate; body[228:]=False; body[205:,:16]=False
    return body
def variant(B,level):
    im=B.copy(); m=CR[...,3]>0; im[m]=CR[m]
    a=.15+.85*level/4.0; g=CRB[...,3]>0
    im[g,:3]=(im[g,:3]*(1-a)+CRB[g,:3]*a).round().astype(np.uint8)
    return im
def setup(B,mask):
    G.LEDGE_Y=228; G.BASE=B.copy(); G.MASK=mask.copy(); G.HEADM=headmask(mask)
    def plate_of(img):
        hole=G.MASK.copy(); hole[218:]=False
        ys,xs=ndi.distance_transform_edt(hole,return_distances=False,return_indices=True)
        pl=img.copy(); pl[hole]=img[ys[hole],xs[hole]]; return pl
    G.plate_of=plate_of; G.PLATE=plate_of(G.BASE)
    G.BOUNDS=[G.calm_row(100,115),G.calm_row(140,155),G.calm_row(175,190),G.calm_row(200,212)]
    def weight(y):
        if y>=228: return 0.0
        ws=[1.0,.75,.5,.25,.1]; return ws[sum(y>=b for b in G.BOUNDS)]
    G.weight=weight
    def tor(fi):
        im=G.BASE.copy()
        for y in range(96,108):
            m=G.HEADM[y]; im[y][m]=im[110][m]
        return im
    G.torso_source=tor; G.frame_with_chains=lambda fi:G.BASE.copy()
def headmask(mask):
    from PIL import ImageDraw
    im=Image.new('L',(W,H),0); ImageDraw.Draw(im).polygon([(40,0),(125,0),(125,60),(118,100),(100,106),(60,106),(48,90),(44,50)],fill=255)
    return (np.array(im)>0)&mask
MASK=mask_of(BASE)
if __name__=='__main__':
    o=BASE.copy(); o[~MASK,:3]=(o[~MASK,:3]*.4+np.array([255,0,255])*.6).astype(np.uint8)
    hm=headmask(MASK); o[hm,:3]=(BASE[hm,:3]*.6+np.array([0,255,0])*.4).astype(np.uint8)
    Image.fromarray(o).convert('RGB').crop((0,0,180,240)).resize((540,720),Image.NEAREST).save('/tmp/tmask.png')
