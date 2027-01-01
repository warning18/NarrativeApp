"""Boom Hammer parts 1,2,3,7 (4,5,6 are final and untouched). 96x96, offset (18,33), foot row 92."""
import sys,os,shutil
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
exec(open('art/pixellab-goblin/seven2.py').read().split("beam96=to96(L_beam)")[0].split("# chunks of the head")[0])
D='art/handoff/goblin-weapons/boom_hammer_slab/parts7_stone/'
def fin(p): return np.array(Image.open(p).convert('RGBA'))
# ---- the beam, continuous end to end at full thickness (same colours as the approved one)
import importlib
BEAMV=(54,63,76);BEAMLT=(124,138,151)
def beam_cells(p0,p1,th=6):
    (x0,y0),(x1,y1)=p0,p1;d=np.array([x1-x0,y1-y0],float);L=np.hypot(*d);d/=L;n=np.array([-d[1],d[0]]);out=[]
    for y in range(64):
        for x in range(64):
            v=np.array([x-x0,y-y0],float);t=v@d;s=v@n
            if 0<=t<=L and abs(s)<=th/2: out.append((x,y,s))
    return out
full=np.zeros((64,64,4),np.uint8)
for (x,y,s) in beam_cells((9,8),(59,58)): full[y,x]=(*(BEAMV if s>-1.9 else BEAMLT),255)
beam96=to96(full);beam96[93:]=0
parts={1:beam96}
L_head_plain=np.zeros((64,64,4),np.uint8);L_head_plain[head]=p3[head]
def block_piece(fx,fy,seed):
    """compact rough stone centred where the head will be: fx,fy = share of the head's width/height, stepped closed outline"""
    ys,xs=np.where(L_head[...,3]>0);cx,cy=xs.mean(),ys.mean();w=xs.max()-xs.min()+1;h=ys.max()-ys.min()+1
    rr=np.random.RandomState(seed);sel=np.zeros((64,64),bool);step=5
    for by in range(0,64,step):
        for bx in range(0,64,step):
            bxc,byc=bx+step/2,by+step/2
            j=rr.uniform(-1.2,1.2)
            if abs(bxc-cx)<=w*fx/2+j*step and abs(byc-cy)<=h*fy/2+rr.uniform(-1.2,1.2)*step: sel[by:by+step,bx:bx+step]=True
    sel&=(L_head[...,3]>0)
    lab,nl=ndi.label(sel)
    if nl>1: sel&=(lab==(int(np.argmax(ndi.sum(sel,lab,range(1,nl+1))))+1))
    a=np.zeros((64,64,4),np.uint8);a[sel]=L_head_plain[sel]
    e=sel&~ndi.binary_erosion(sel,border_value=0);a[e]=(0,0,0,255)
    return a
parts[2]=over(beam96,to96(block_piece(0.5,0.5,3)))
parts[3]=over(beam96,to96(block_piece(0.76,0.76,5)))
# ---- 7: part 6's stack plus a fourth whole slab behind at the upper right; glow follows the existing cracks and meets where slabs touch
six=fin('/tmp/trs/keep/boom_hammer_part_6.png')
head96=to96(L_head);headE96=to96(L_head_ember)
def darker(a,f=0.8):
    b=a.copy();m=(b[...,3]>0)&(b[...,:3].sum(2)>120);b[m,:3]=(b[m,:3]*f).astype(np.uint8);return b
s4=darker(rot96(headE96,-10,HC,dx=14,dy=-19))
seven=over(s4,six)
# connect cracks where slabs touch: ember endpoints of neighbouring slabs joined by 1-2 px lines when close
def emb_mask(a): return (a[...,3]>0)&(a[...,0]>=250)&(a[...,2]<120)
em=emb_mask(seven)
lab,nl=ndi.label(em,structure=np.ones((3,3)))
ends=[]
for l in range(1,nl+1):
    ys,xs=np.where(lab==l)
    if len(ys)<4: continue
    i0=np.argmin(ys);i1=np.argmax(ys);ends.append(((xs[i0],ys[i0]),(xs[i1],ys[i1])))
im=Image.fromarray(seven);d=ImageDraw.Draw(im)
EM=(255,140,20,255);EM2=(255,190,60,255)
for i in range(len(ends)):
    for j in range(len(ends)):
        if i==j: continue
        a=ends[i][0];b=ends[j][1]      # top end of one crack to the bottom end of another
        dd=np.hypot(a[0]-b[0],a[1]-b[1])
        if 1<dd<=10: d.line([a,b],fill=EM,width=1)
seven=np.array(im)
ys7=np.where(seven[...,3]>0)[0];xs7=np.where(seven[...,3]>0)[1]
print('7 bbox',xs7.min(),xs7.max(),ys7.min(),ys7.max(),'px',int((seven[...,3]>0).sum()))
parts[7]=seven
bg=(46,54,68,255);sh=Image.new('RGBA',(7*196,196),bg)
for i in range(1,8):
    a=parts[i] if i in parts else fin(f'/tmp/trs/keep/boom_hammer_part_{i}.png')
    b=Image.fromarray(a).getbbox();print(i,b,'px',int((a[...,3]>0).sum()),'bottom',b[3]-1)
    if i in parts: Image.fromarray(a).save(D+f'boom_hammer_part_{i}.png')
    sh.alpha_composite(Image.fromarray(a).resize((192,192),Image.NEAREST),((i-1)*196+2,2))
sh.save(D+'parts_sheet.png')
