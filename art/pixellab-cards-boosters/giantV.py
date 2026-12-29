"""Void Sovereign (void_sovereign): body-only slow breath of the upper body and arms; the sky seen through his hollow chest is plate and stays; the stairs inside glow slowly.
The smoke around the legs is weather of the plate and is left still (the old sand-column strip is not used)."""
import sys,os,json,hashlib;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
import giantJ as G
C='/tmp/fp/assets/visuals/colossus/'
def rgba(n): return np.array(Image.open(C+n).convert('RGBA'))
BASE=rgba('hollow_base.png'); ST=rgba('hollow_stairs.png'); STG=rgba('hollow_stairs_glow.png'); MSK=rgba('hollow_mask.png')
H,W=320,180
def poly(p):
    im=Image.new('L',(W,H),0); ImageDraw.Draw(im).polygon(p,fill=255); return np.array(im)>0
HP=[(88,16),(96,19),(100,28),(99,40),(95,50),(92,58),(84,58),(76,50),(73,42),(72,32),(75,22),(82,17)]
def variant(level):
    im=BASE.copy()
    m=ST[...,3]>0; im[m]=ST[m]
    a=level/8.0; g=STG[...,3]>0
    im[g,:3]=(im[g,:3]*(1-a)+STG[g,:3]*a).round().astype(np.uint8)
    return im
def body_mask(B):
    rgb=B[...,:3].astype(int); r,g,b=rgb[...,0],rgb[...,1],rgb[...,2]; s=rgb.sum(2)
    body=(((r>=b+25)&(s<500))|(s<210))
    body&=~((s>=380)&(((np.arange(W)[None,:]>=116))|((np.arange(H)[:,None]>=170)&(np.arange(W)[None,:]<70))))
    body[:,:30]=False; body[:,140:]=False; body[:12]=False; body[228:]=False
    body[166:,58:124]=False
    body[166:,124:]&=(s<260)[166:,124:]
    body=ndi.binary_closing(body,iterations=1)
    lab,n=ndi.label(body); sz=ndi.sum(body,lab,range(1,n+1))
    body=np.isin(lab,[i+1 for i,v in enumerate(sz) if v>60])
    return body
REF=variant(4)
MASK=body_mask(REF)|poly(HP)|(ST[...,3]>0)
MASK=ndi.binary_dilation(MASK,iterations=1)&(MASK|ndi.binary_dilation(poly(HP),iterations=2))|MASK
HEADM=ndi.binary_dilation(poly(HP),iterations=1)&MASK
if __name__=='__main__':
    o=REF.copy(); o[~MASK,:3]=(o[~MASK,:3]*.4+np.array([255,0,255])*.6).astype(np.uint8)
    o[HEADM,:3]=(REF[HEADM,:3]*.55+np.array([0,255,0])*.45).astype(np.uint8)
    Image.fromarray(o).convert('RGB').crop((20,0,160,240)).resize((560,960),Image.NEAREST).save('/tmp/hmask.png')
