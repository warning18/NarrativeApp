"""Seven parts for the four weapons, built from the ground up (Manager, 1 Jan): 1-3 keep the lower quarter/half/three quarters of the approved weapon behind one stepped slanted cut; 4 whole; 5.. as approved or reworked. python3 seven5.py"""
import sys,os
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
D='art/handoff/goblin-weapons/stills4/';K='/tmp/trs/keep4/'
def ld(n): return np.array(Image.open(D+f'{n}_cut_64.png').convert('RGBA'))
def kp(w,i): return np.array(Image.open(K+f'{w}_{i}.png').convert('RGBA'))
MID=(89,100,109,255);BLK=(0,0,0,255);GRN=(150,210,60,255);GRN2=(90,150,40,255)
def to96(a,ox,oy):
    c=np.zeros((96,96,4),np.uint8);ys,xs=np.where(a[...,3]>0)
    for y,x in zip(ys,xs):
        if 0<=y+oy<96 and 0<=x+ox<96: c[y+oy,x+ox]=a[y,x]
    return c
def over(b,t):
    o=b.copy();m=t[...,3]>0;o[m]=t[m];return o
def shift(a,dx,dy): return np.roll(np.roll(a,dy,0),dx,1)
def unglow(a):
    b=a.copy();r,g,bl=b[...,0].astype(int),b[...,1].astype(int),b[...,2].astype(int)
    m=(b[...,3]>0)&(((r>g+40)&(r>170))|((g>r+40)&(g>120)&(bl<120)))
    b[m]=MID;return b
def cut_from_ground(A,frac,y_top_stone,y_bot,seed,iron_top_rows):
    """keep what lies below one slanted, stepped line; frac = share of the stone height kept; iron on top (above y_top_stone) is dropped"""
    ys,xs=np.where(A[...,3]>0);x0,x1=xs.min(),xs.max();H=y_bot-y_top_stone
    line_y=y_bot-frac*H
    rr=np.random.RandomState(seed);steps=[rr.randint(-3,4) for _ in range(3)]
    out=np.zeros_like(A);sel=np.zeros(A.shape[:2],bool)
    for y in range(64):
        for x in range(64):
            if A[y,x,3]==0: continue
            seg=min(2,int((x-x0)/max(1,(x1-x0+1))*3))
            ly=line_y+steps[seg]*1.5+(x-(x0+x1)/2)*0.10      # slightly slanted, three big steps
            if y>=ly and y>=iron_top_rows: sel[y,x]=True
    lab,nl=ndi.label(sel)
    if nl>1: sel&=(lab==(int(np.argmax(ndi.sum(sel,lab,range(1,nl+1))))+1))
    out[sel]=A[sel]
    e=sel&~ndi.binary_erosion(sel,border_value=1)
    # closed outline on the cut: the boundary pixels that face empty space above
    cutedge=sel&~ndi.binary_erosion(sel,structure=np.array([[0,1,0],[0,1,0],[0,0,0]],bool),border_value=1)
    out[cutedge]=BLK
    return unglow(out)
W={'bomb':(14,62,14),'machine':(16,50,17),'pump':(18,62,19)}   # y of the stone top, bottom; rows above belong to the iron top
res={}
for w in ('bomb','machine','pump'):
    A=ld(w);ys,xs=np.where(A[...,3]>0);ox=48-(xs.min()+xs.max())//2;oy=93-(ys.max()+1)
    ytop,ybot,irontop=W[w]
    parts={}
    for i,(f,sd) in enumerate(((0.25,1),(0.5,2),(0.75,3)),1):
        p=cut_from_ground(A,f,ytop,ybot,sd,irontop)
        parts[i]=to96(p,ox,oy)
    parts[4]=kp(w,4)
    res[w]=(parts,(ox,oy,A))
# ---- bomb: 5,6 kept; 7 = a third boulder on top behind the fuse + a second green crack on each boulder
def add_crack(a,dx=0,dy=0,path=None):
    im=Image.fromarray(a);d=ImageDraw.Draw(im)
    d.line([(x+dx,y+dy) for x,y in path],fill=GRN,width=1);d.line([(x+dx+1,y+dy) for x,y in path],fill=GRN2,width=1);return np.array(im)
parts,(ox,oy,A)=res['bomb']
b4=kp('bomb',4);b5=kp('bomb',5);b6=kp('bomb',6)
stone=np.zeros_like(A);iron_mask=np.zeros(A.shape[:2],bool);iron_mask[0:13,24:58]=True;iron_mask[36:44,50:64]=True
stone[(A[...,3]>0)&~iron_mask]=A[(A[...,3]>0)&~iron_mask]
st96=to96(stone,ox,oy)
crack2=[(44,24),(48,30),(44,36),(48,42),(46,48)]
top=shift(st96,0,-16)
top=add_crack(top,ox,oy-16,crack2)
seven=over(top,b6)
seven=add_crack(seven,ox,oy,crack2)       # second crack on the front boulder
parts[5]=b5;parts[6]=b6;parts[7]=seven
res['bomb']=(parts,(ox,oy,A))
# ---- machine: 5,6 kept; 7 = a wider block on top, a second ember line
parts,(ox,oy,A)=res['machine']
m5=kp('machine',5);m6=kp('machine',6)
stone=np.zeros_like(A);iron=np.zeros(A.shape[:2],bool);iron[0:16,34:60]=True;iron[45:52,4:62]=True
stone[(A[...,3]>0)&~iron]=A[(A[...,3]>0)&~iron]
st96=to96(stone,ox,oy)
wide=over(shift(st96,-8,0),shift(st96,8,0))
blockt=shift(wide,0,-22)
blockt=blockt.copy()
# second ember line on the block: copy of the fire slit colours moved up
em=(st96[...,3]>0)&(st96[...,0]>=250)&(st96[...,2]<120)
emb=np.zeros_like(st96);emb[em]=st96[em]
blockt=over(blockt,shift(emb,0,-22))
m7=over(blockt,m6.copy())
m7=np.where((m6[...,3]>0)[...,None],m6,m7)
parts[5]=m5;parts[6]=m6;parts[7]=m7
res['machine']=(parts,(ox,oy,A))
# ---- pump: 5 kept; 6 and 7 taller: one more column stage under the lever each time, ember through all stages
parts,(ox,oy,A)=res['pump']
p5=kp('pump',5);parts[5]=p5
def stage_insert(a,cut_row,h,n):
    """duplicate the rows [cut_row,cut_row+h) n times, the lever and everything above moves up"""
    out=np.zeros_like(a)
    top=a[:cut_row];slice_=a[cut_row:cut_row+h];bot=a[cut_row:]
    ys=np.where(a[...,3]>0)[0]
    # new stack: top part shifted up by n*h, then n+1 copies of the slice region is implicit by repeating it
    seq=[top]+[slice_]*n+[bot]
    full=np.concatenate(seq,0)            # height 96+n*h
    full=full[full.shape[0]-96:]          # keep the bottom 96 rows (foot stays on row 92)
    return full
def ember_through(a,x):
    ys=np.where(a[...,3]>0)[0]
    return a
s6=stage_insert(p5,60,12,1);s7=stage_insert(p5,60,12,2)
# an ember line through all the stages: the pump's ember column (thin vertical), redrawn from below the lever to the nozzle
def draw_ember(a,xs_):
    b=a.copy();ys=np.where(a[...,3]>0)[0];ytop=ys.min()+16;ybot=86
    for x in xs_:
        for y in range(ytop,ybot):
            if b[y,x,3]>0 and not (b[y,x,:3]==0).all(): b[y,x]=(255,140,20,255)
    return b
# find the ember columns of part 5
em=(p5[...,0]>=250)&(p5[...,2]<120)&(p5[...,3]>0);cols=sorted(set(np.where(em)[1]))
print('pump ember cols',cols)
parts[6]=draw_ember(s6,cols);parts[7]=draw_ember(s7,cols)
res['pump']=(parts,(ox,oy,A))
# ---- crossbow: 1 bow (kept); 2 bow + front half of the body attached; 3 bow + three quarters without the gear; 4 kept; 5 kept; 6, 7 bodies stacked above, parallel, neatly offset
A=ld('crossbow');ys,xs=np.where(A[...,3]>0);ox=48-(xs.min()+xs.max())//2;oy=93-(ys.max()+1)
bow=np.zeros(A.shape[:2],bool);bow[8:48,50:64]=True;bow[43:54,3:50]=True
parts={1:kp('crossbow',1)}
body=np.zeros_like(A);body[(A[...,3]>0)&~bow]=A[(A[...,3]>0)&~bow];bowA=np.zeros_like(A);bowA[bow&(A[...,3]>0)]=A[bow&(A[...,3]>0)]
body=unglow(body)
def front_of_body(frac,gear):
    ys_,xs_=np.where(body[...,3]>0);x0,x1=xs_.min(),xs_.max()
    sel=np.zeros(body.shape[:2],bool);rr=np.random.RandomState(7)
    for y in range(64):
        for x in range(64):
            if body[y,x,3]==0: continue
            seg=int(y/22);lim=x1-frac*(x1-x0)+[0,-3,2][seg%3]*2+(y-30)*0.15
            if x>=lim: sel[y,x]=True
    if not gear: sel[0:26,10:34]=sel[0:26,10:34]&False if False else sel[0:26,10:34]
    lab,nl=ndi.label(sel)
    if nl>1: sel&=(lab==(int(np.argmax(ndi.sum(sel,lab,range(1,nl+1))))+1))
    if not gear: sel[0:24,12:32]=False
    a=np.zeros_like(body);a[sel]=body[sel]
    cutedge=sel&~ndi.binary_erosion(sel,structure=np.array([[0,0,0],[1,1,0],[0,0,0]],bool),border_value=1);a[cutedge]=BLK
    return a
# the bow stays exactly where it is; the body part touches the bow at the front end
parts[2]=over(to96(bowA,ox,oy),to96(front_of_body(0.5,True),ox,oy))
parts[3]=over(to96(bowA,ox,oy),to96(front_of_body(0.76,False),ox,oy))
parts[4]=kp('crossbow',4);parts[5]=kp('crossbow',5)
b4=to96(A,ox,oy);body96=to96(body_full:=np.where(bow[...,None],0,A).astype(np.uint8),ox,oy)
# stacked above: same orientation, neatly offset; copy k sits (+6,-11)*k from the body, behind everything, one bow
c1=shift(body96,6,-11);c2=shift(body96,12,-22)
def clampin(a,m=2):
    ys,xs=np.where(a[...,3]>0);dx=max(0,m-xs.min())-max(0,xs.max()-(95-m));dy=max(0,m-ys.min())-max(0,ys.max()-(95-m));return np.roll(np.roll(a,dy,0),dx,1)
parts[6]=over(over(c1,b4),np.zeros_like(b4))
parts[6]=over(c1,kp('crossbow',5)) if False else over(c1,b4)
parts[7]=over(c2,over(c1,b4))
res['crossbow']=(parts,(ox,oy,A))
bg=(46,54,68,255);sheet=Image.new('RGBA',(7*196,4*196),bg)
for r,w in enumerate(('crossbow','bomb','machine','pump')):
    parts=res[w][0];Dw=D+f'{w}_parts7/'
    for i in range(1,8):
        a=parts[i].copy()
        lab,nl=ndi.label(a[...,3]>0,structure=np.ones((3,3)));sz=ndi.sum(a[...,3]>0,lab,range(1,nl+1))
        for l in range(1,nl+1):
            if sz[l-1]<18: a[lab==l]=0
        ys,xs=np.where(a[...,3]>0)
        print(w,i,(xs.min(),ys.min(),xs.max()+1,ys.max()+1),'px',int((a[...,3]>0).sum()))
        Image.fromarray(a).save(Dw+f'{w}_part_{i}.png')
        sheet.alpha_composite(Image.fromarray(a).resize((192,192),Image.NEAREST),((i-1)*196+2,r*196+2))
sheet.save(D+'four_weapons_parts_sheet.png')
