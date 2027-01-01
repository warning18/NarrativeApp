"""Boom Hammer in 7 parts, growing by STONE only: every piece is cut from the approved slab (rotated/cropped, same greys), head centre and foot row fixed. 96x96, offset (18,33)."""
import sys,os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
OFF=(18,33)
def ld(n): return np.array(Image.open(f'art/pixellab-goblin/raw/parts/{n}.png').convert('RGBA'))
p1,p3,p4=ld('p1'),ld('p3'),ld('p4')
beam=p1[...,3]>0
same=(p3==p1).all(2)&beam
head=(p3[...,3]>0)&~same            # the approved head without beam, ember, tube
diff=(p4!=p3).any(2)&(p4[...,3]>0)
ember=diff&(p4[...,0]>p4[...,2]+40)&(p4[...,1]>40)
rustc=((p4[...,:3]==(192,114,59)).all(2)|(p4[...,:3]==(150,71,19)).all(2)|(p4[...,:3]==(114,44,8)).all(2))&(p4[...,3]>0)
tube=(rustc|((p4[...,0]==0)&(p4[...,1]==0)&diff&(np.arange(64)[None,:]>=44)&(np.arange(64)[:,None]>=26)&(np.arange(64)[:,None]<=35)))
def layer(mask,src):
    a=np.zeros((64,64,4),np.uint8);a[mask]=src[mask];return a
L_head=layer(head,p4)         # head as in the approved picture (ember excluded)
L_head_ember=layer(head|ember,p4)
L_tube=layer(tube,p4)
L_beam=layer(beam,p1)
# a beam outline for the bare beam
def outline(a,col=(0,0,0,255)):
    m=a[...,3]>0;e=ndi.binary_dilation(m,structure=np.ones((3,3)))&~m;o=a.copy();o[e]=col;return o
def to96(a):
    c=np.zeros((96,96,4),np.uint8);h=96-OFF[1];w=96-OFF[0];c[OFF[1]:,OFF[0]:OFF[0]+min(64,w)]=a[:h,:min(64,w)];return c
def rot96(a96,angle,center,dx=0,dy=0):
    S=4;im=Image.fromarray(a96).resize((96*S,96*S),Image.NEAREST)
    r=im.rotate(angle,resample=Image.NEAREST,center=(center[0]*S,center[1]*S))
    a=np.array(resample(r,96,96));a[...,3]=np.where(a[...,3]>127,255,0)
    return np.roll(np.roll(a,dy,0),dx,1)
def over(bottom,top):
    o=bottom.copy();m=top[...,3]>0;o[m]=top[m];return o
def shift(a,dx,dy): return np.roll(np.roll(a,dy,0),dx,1)
HC=(OFF[0]+30,OFF[1]+28)      # head centre (64-space (30,28))
# chunks of the head: a slice across the block along the beam axis (so it sits ON the beam), edge in 2-3 big square steps, closed outline
ys,xs=np.where(L_head[...,3]>0);u=(xs+ys).astype(float);ust=np.sort(u)
def chunk(frac,seed):
    thr=ust[int(len(ust)*frac)-1];sel=np.zeros((64,64),bool)
    rr=np.random.RandomState(seed);step=9;off=rr.randint(0,4)
    for y in range(64):
        for x in range(64):
            if L_head[y,x,3]>0:
                qy=(y//step)*step;qx=(x//step)*step       # blocky steps
                if (qx+qy+step)+off<=thr+step//2: sel[y,x]=True
    a=np.zeros((64,64,4),np.uint8);a[sel]=L_head[sel]
    lab,nl=ndi.label(sel)
    if nl>1:
        sizes=ndi.sum(sel,lab,range(1,nl+1));sel&=(lab==(int(np.argmax(sizes))+1));a[~sel]=0
    e=sel&~ndi.binary_erosion(sel,border_value=1)
    a[e]=(0,0,0,255)
    return a
beam96=to96(L_beam)
b1=beam96
parts={}
parts[1]=b1
parts[2]=over(beam96,to96(chunk(0.36,1)))
parts[3]=over(beam96,to96(chunk(0.70,2)))
full=over(over(beam96,to96(L_head_ember)),to96(L_tube))
parts[4]=full
# 5: a second slab wedged against the back (up and right, rotated), a second short tube
head96=to96(L_head);headE96=to96(L_head_ember);tube96=to96(L_tube)
s2=rot96(headE96,14,HC,dx=8,dy=-7)
t2=rot96(tube96,-20,HC,dx=6,dy=-11)
parts[5]=over(over(over(beam96,s2),to96(L_head_ember)),to96(L_tube))
# 6: a third slab on top, out of line, a second ember crack (beam unchanged)
s3=rot96(headE96,-16,HC,dx=-2,dy=-15)
parts[6]=over(over(over(beam96,s2),s3),over(to96(L_head_ember),to96(L_tube)))
# 7: a much bigger fourth slab BEHIND (three fused copies, a value darker), the head leaning over the beam, the ember cracks joined in one branching line
def darker(a,f=0.78):
    b=a.copy();m=(b[...,3]>0)&(b[...,:3].sum(2)>120);b[m,:3]=(b[m,:3]*f).astype(np.uint8);return b
back=np.zeros((96,96,4),np.uint8)
for ang,dx,dy in ((10,-26,-6),(-6,-14,-22),(22,-34,8),(0,-20,-4)):
    back=over(back,darker(rot96(head96,ang,HC,dx=dx,dy=dy)))
front=over(over(s3,s2),over(to96(L_head_ember),to96(L_tube)))
lean=rot96(front,10,(OFF[0]+40,OFF[1]+50),dx=6,dy=0)
full7=over(over(over(back,beam96),lean),np.zeros_like(back))
from PIL import ImageDraw
im7=Image.fromarray(full7);d=ImageDraw.Draw(im7)
EMB=(255,140,20,255);EMB2=(255,190,60,255)
path=[(34,90),(40,80),(46,70),(44,60),(52,50),(50,40),(56,30),(52,20),(42,14)]
br=[[(46,70),(60,62),(68,54)],[(44,60),(32,54),(22,46)],[(52,50),(38,42),(26,30)],[(50,40),(64,36),(72,28)]]
for pts in [path]+br:
    d.line(pts,fill=EMB,width=3);d.line(pts,fill=EMB2,width=1)
a7=np.array(im7)
lab,nl=ndi.label(a7[...,3]>0,structure=np.ones((3,3)))
sz=ndi.sum(a7[...,3]>0,lab,range(1,nl+1))
for l in range(1,nl+1):
    if sz[l-1]<60: a7[lab==l]=0
ys7=np.where(a7[...,3]>0)[0];a7=shift(a7,0,92-ys7.max())
parts[7]=a7
D='art/handoff/goblin-weapons/boom_hammer_slab/parts7_stone/';os.makedirs(D,exist_ok=True)
bg=(46,54,68,255);sh=Image.new('RGBA',(7*196,196),bg);sil=Image.new('RGBA',(7*196,196),bg)
for i in range(1,8):
    a=parts[i];b=Image.fromarray(a).getbbox();print(i,b,'px',int((a[...,3]>0).sum()),'bottom',b[3]-1)
    Image.fromarray(a).save(D+f'boom_hammer_part_{i}.png')
    sh.alpha_composite(Image.fromarray(a).resize((192,192),Image.NEAREST),((i-1)*196+2,2))
    o=np.zeros_like(a);o[a[...,3]>0]=(230,230,230,255);sil.alpha_composite(Image.fromarray(o).resize((192,192),Image.NEAREST),((i-1)*196+2,2))
sh.save(D+'parts_sheet.png');sil.save(D+'silhouettes.png')
