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
# chunks of the head: by projection along the head's long axis (bottom-left -> top-right)
ys,xs=np.where(L_head[...,3]>0);proj=(xs-ys).astype(float)
order=np.argsort(proj);n=len(order)
rng=np.random.RandomState(4)
def chunk(frac):
    sel=np.zeros((64,64),bool);thr=proj[order[int(n*frac)]]
    for y in range(64):
        jag=rng.randint(-3,4)
        for x in range(64):
            if L_head[y,x,3]>0 and (x-y)+jag<=thr: sel[y,x]=True
    a=np.zeros((64,64,4),np.uint8);a[sel]=L_head[sel];return outline_cut(a,sel)
def outline_cut(a,sel):
    """black edge on the exposed break, the original edge stays"""
    m=sel;e=m&~ndi.binary_erosion(m);o=a.copy();o[e]=(0,0,0,255);return o
beam96=to96(L_beam)
b1=to96(outline(L_beam))
parts={}
parts[1]=b1
parts[2]=over(beam96,to96(chunk(0.34)))
parts[3]=over(beam96,to96(chunk(0.68)))
full=over(over(beam96,to96(L_head_ember)),to96(L_tube))
parts[4]=full
# 5: a second slab wedged against the back (up and right, rotated), a second short tube
head96=to96(L_head);headE96=to96(L_head_ember);tube96=to96(L_tube)
s2=rot96(headE96,14,HC,dx=8,dy=-7)
t2=rot96(tube96,-20,HC,dx=6,dy=-11)
parts[5]=over(over(over(beam96,s2),to96(L_head_ember)),over(to96(L_tube),t2))
# 6: a third slab on top, out of line, longer beam, a second ember crack
s3=rot96(headE96,-16,HC,dx=-2,dy=-15)
beam_long=beam96.copy()
ex=to96(np.zeros((64,64,4),np.uint8))
# lengthen the beam at its upper-left stub by 8 px (the foot stays on row 92)
stub=np.zeros_like(L_beam);mk=np.zeros((64,64),bool);mk[:18,:18]=True;mk&=(L_beam[...,3]>0);stub[mk]=L_beam[mk]
for t in range(1,9): ex=over(ex,shift(to96(stub),-t,-t))
parts[6]=over(over(over(over(ex,beam96),s2),s3),over(over(to96(L_head_ember),to96(L_tube)),t2))
# 7: a fourth slab, the head about twice the size of 4, leaning: all slabs rotated together a little, all cracks glowing (ember copies), and a bigger second tube
s4=rot96(headE96,30,HC,dx=-12,dy=-6)
group=over(over(over(s4,s2),s3),over(to96(L_head_ember),to96(L_tube)))
lean=rot96(group,8,(OFF[0]+59,OFF[1]+58))
parts[7]=over(over(ex,beam96),over(lean,rot96(t2,8,(OFF[0]+59,OFF[1]+58))))
parts[1]=shift(parts[1],0,-1);parts[7]=shift(parts[7],0,-2)
D='art/handoff/goblin-weapons/boom_hammer_slab/parts7_stone/';os.makedirs(D,exist_ok=True)
bg=(46,54,68,255);sh=Image.new('RGBA',(7*196,196),bg);sil=Image.new('RGBA',(7*196,196),bg)
for i in range(1,8):
    a=parts[i];b=Image.fromarray(a).getbbox();print(i,b,'px',int((a[...,3]>0).sum()),'bottom',b[3]-1)
    Image.fromarray(a).save(D+f'boom_hammer_part_{i}.png')
    sh.alpha_composite(Image.fromarray(a).resize((192,192),Image.NEAREST),((i-1)*196+2,2))
    o=np.zeros_like(a);o[a[...,3]>0]=(230,230,230,255);sil.alpha_composite(Image.fromarray(o).resize((192,192),Image.NEAREST),((i-1)*196+2,2))
sh.save(D+'parts_sheet.png');sil.save(D+'silhouettes.png')
