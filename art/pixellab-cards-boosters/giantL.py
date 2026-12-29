"""Lantern giant (tower_lantern_giant): body-only slow breath, cage flame and lantern glow; the plate never moves."""
import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
import giantJ as G
C='/tmp/fp/assets/visuals/colossus/'
def rgba(n): return np.array(Image.open(C+n).convert('RGBA'))
BASE=rgba('lantern_base.png'); GLOW=rgba('lantern_glow.png'); GLOWB=rgba('lantern_glow_bright.png')
STRIP=rgba('lantern_flame_6f.png'); FL=[STRIP[:,i*180:(i+1)*180] for i in range(6)]
H,W=320,180
P=[(92,19),(102,21),(110,27),(114,36),(116,50),(117,64),(120,72),(125,76),(135,82),(148,87),(150,92),(146,105),(150,112),(154,122),(158,132),(162,145),(165,160),(165,175),(163,190),(167,198),(165,214),(156,225),(151,233),(155,246),(160,262),(160,319),(21,319),(21,262),(25,246),(27,235),(18,224),(13,214),(10,200),(11,180),(12,165),(16,148),(20,130),(26,110),(27,100),(28,90),(30,86),(40,82),(55,77),(62,72),(66,64),(67,50),(70,36),(75,27),(82,21)]
HP=[(92,19),(102,21),(110,27),(114,36),(116,50),(117,64),(120,72),(121,92),(63,92),(62,72),(66,64),(67,50),(70,36),(75,27),(82,21)]
def poly(p):
    im=Image.new('L',(W,H),0); ImageDraw.Draw(im).polygon(p,fill=255); return np.array(im)>0
# window plate (flooded from the sky between the outlines) is never body
def window_plate(B):
    rgb=B[...,:3].astype(int)
    dark=rgb.sum(2)<=75
    free=~ndi.binary_dilation(dark,iterations=1)
    lab,n=ndi.label(free); pl=np.zeros_like(free)
    for x,y in [(30,60),(150,60),(60,30),(120,30),(20,95),(160,100)]:
        if lab[y,x]: pl|=lab==lab[y,x]
    return pl
WIN=window_plate(BASE)
MASK=poly(P)&~WIN
MASK=ndi.binary_dilation(MASK,iterations=1)&poly(P) if False else MASK
HEADM=poly(HP)&MASK
HEAD=rgba('lantern_head.png')
def over(dst,src):
    a=src[...,3:4]>0
    return np.where(a,src,dst)
def variant(f,level):
    im=BASE.copy()
    im=over(im,GLOW)
    if level:
        a=level/4.0; m=GLOWB[...,3]>0
        im[m,:3]=(im[m,:3]*(1-a)+GLOWB[m,:3]*a).round().astype(np.uint8)
    im=over(im,FL[f]); im=over(im,HEAD)
    return im
def setup():
    G.LEDGE_Y=258
    G.BASE=variant(0,0)
    G.MASK=MASK.copy(); G.MASK[258:]=False; G.HEADM=HEADM&G.MASK
    def plate_of(img):
        hole=G.MASK.copy(); hole[238:]=False
        ys,xs=ndi.distance_transform_edt(hole,return_distances=False,return_indices=True)
        pl=img.copy(); pl[hole]=img[ys[hole],xs[hole]]; return pl
    G.plate_of=plate_of
    G.PLATE=plate_of(G.BASE)
    G.BOUNDS=[G.calm_row(125,140),G.calm_row(170,185),G.calm_row(205,220),G.calm_row(235,250)]
    def tor(fi):
        im=G.BASE.copy()
        for y in range(84,93):
            m=G.HEADM[y]; im[y][m]=im[94][m]
        return im
    G.torso_source=tor; G.frame_with_chains=lambda fi:G.BASE.copy()
if __name__=='__main__':
    o=BASE.copy(); o[~MASK,:3]=(o[~MASK,:3]*.35+np.array([255,0,255])*.65).astype(np.uint8)
    o[HEADM,:3]=(BASE[HEADM,:3]*.5+np.array([0,255,0])*.5).astype(np.uint8)
    Image.fromarray(o).convert('RGB').resize((360,640),Image.NEAREST).save('/tmp/lmask.png')
