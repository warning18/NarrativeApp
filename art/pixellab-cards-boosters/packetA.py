"""Packet direction A: today's sealed letter made richer: a paper tint per kind, a stitched/embossed inner border, reinforced corners, a deeper ribbon, a LARGER seal (r 16 for 14), cards as today.
Uses art/pixellab-packets/draw2.py (PKW=46 SEALR=16). By code. python3 packetA.py"""
import os,sys
os.environ['PKW']='46'; os.environ['SEALR']='16'
sys.path.insert(0,'art/pixellab-packets')
import numpy as np
from PIL import Image
import draw2 as D2
from scipy import ndimage as ndi
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAPER_SRC=['E7D5B3','D7B594','C09473','AD7757','7A4841','4D2B32']
PAPER_ALIAS={'purse':'gear','dominion':'gear','mire':'supplies','penitents':'crows','compact':'supplies','vigil':'gear'}
PAPER={'gear':['E7D5B3','D7B594','C09473','AD7757','7A4841','4D2B32'],'supplies':['EBE2C0' if False else 'E7D5B3','D7B594','C09473','AD7757','7A4841','4D2B32'],'crows':['D7B594','C09473','AD7757','7A4841','4D2B32','341C27']}
def tint(a,kind):
    out=a.copy(); lut={H(s):H(d) for s,d in zip(PAPER_SRC,PAPER[PAPER_ALIAS.get(kind,kind)])}
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            if a[y,x,3] and tuple(a[y,x,:3]) in lut: out[y,x,:3]=lut[tuple(a[y,x,:3])]
    return out
def enrich(a,kind):
    """an embossed inner border 3 px inside the paper's edge (a dashed stitch), reinforced corner triangles, and a darker lower hem"""
    al=a[...,3]>0; dist=ndi.distance_transform_edt(al)
    P=[H(c) for c in PAPER[PAPER_ALIAS.get(kind,kind)]]; INK=(9,10,20,255)
    out=a.copy(); h,w=al.shape
    ys,xs=np.where(al); y0=ys.min()
    for y in range(h):
        for x in range(w):
            if not al[y,x]: continue
            d=dist[y,x]
            if 3.5<d<=4.5 and y>y0+14 and ((x+y)%3!=0):
                out[y,x,:3]=P[0] if (x<w//2 or y<h//2) else P[3]
    # corner reinforcements on the lower corners: a 6 px triangle in the darker paper with an ink edge
    ys2=np.where(al.any(1))[0]; yb=ys2.max()
    for (x0,fx) in ((2,1),(w-3,-1)):
        for k in range(7):
            for j in range(7-k):
                x=x0+fx*j; y=yb-2-k
                if 0<=x<w and al[y,x]: out[y,x,:3]=P[3] if j+k<5 else P[4]
        for k in range(7):
            x=x0+fx*(6-k); y=yb-2-k
            if 0<=x<w and al[y,x]: out[y,x]=INK
    return out
def make(kind,state):
    clan=kind in ('crows','dominion','mire','penitents','compact','vigil')
    if clan: im=D2.compose(kind,state,tall=16,emb=D2.clan_emblem(kind,18),wide=True)
    else: im=D2.compose(kind,state,emb=D2.emb2(kind))
    a=np.array(im.convert('RGBA')); a=enrich(tint(a,kind),kind); return Image.fromarray(a)
if __name__=='__main__':
    os.makedirs('art/pixellab-cards-boosters/packets/A',exist_ok=True)
    W=Image.new('RGBA',(21*104,340),(52,60,76,255)); x=6
    for kind in ('gear','supplies','purse','crows','dominion','mire','penitents'):
        for st in ('closed','cracked','open'):
            im=make(kind,st); im.save(f'art/pixellab-cards-boosters/packets/A/packet_A_{kind}_{st}.png'); W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,4)); x+=104
    W.convert('RGB').save('/tmp/pA.png')
