import sys,os;os.chdir('/home/user/NarrativeApp');sys.path.insert(0,'art/pixellab-goblin')
from cut4 import *
from PIL import ImageDraw
import numpy as np
EMB=(255,140,20);EMB2=(255,190,60);GRN=(150,210,60);GRN2=(90,150,40)
def poly_mask(pts):
    im=Image.new('L',(64,64),0);ImageDraw.Draw(im).polygon(pts,fill=255);return np.array(im)>0
def outline_inside(k,mask,col=1):
    er=ndi.binary_erosion(mask);edge=mask&~er
    k[edge]=col;return k
res={}
# ---------------- BOMB: outline redrawn by hand
k0=base_flat('bomb')
body=poly_mask([(6,58),(3,46),(7,34),(14,24),(20,16),(30,13),(42,14),(50,22),(56,32),(60,44),(58,56),(48,61),(28,62),(14,61)])
k=np.zeros_like(k0)
for y in range(64):
    for x in range(64):
        if body[y,x]:
            v=k0[y,x]
            k[y,x]=v if v in (2,3,4) else (2 if y>46 else 3)     # old outline/empty -> stone (darker at the base)
# keep the fuse pipe (rows above 15) from the original
pipe=np.zeros((64,64),bool);pipe[0:15,24:58]=True
for y in range(0,15):
    for x in range(24,58):
        if k0[y,x]>0 and not body[y,x]: k[y,x]=k0[y,x]
        elif k0[y,x]>0 and y<11: k[y,x]=k0[y,x]
k=outline_inside(k,body)
# the right patch becomes stone with one crack
k[30:50,38:58]=np.where(body[30:50,38:58],3,0)
for y in range(30,35):
    for x in range(38,58):
        if body[y,x] and (x-38)<(35-y)*5: k[y,x]=4
for (x,y) in ((44,33),(45,34),(45,35),(46,36),(46,37),(47,38),(47,39),(46,40),(46,41),(45,42),(45,43),(44,44),(44,45)): 
    if body[y,x]: k[y,x]=2
# re-draw the body outline over the patch
k=outline_inside(k,body)
extra=[]
# carry bar: straight and squared, at mid height on the right
for x in range(52,63):
    extra+= [(x,37,BLK),(x,38,LIGHT),(x,39,DARK),(x,40,DARK),(x,41,DARK),(x,42,BLK)]
for y in range(37,43): extra.append((62,y,BLK))
# green crack down to the middle
extra+=line([(23,21),(25,26),(20,31),(24,36),(28,41),(31,46)],GRN,1)+line([(24,21),(26,26),(21,31),(25,36),(29,41),(32,46)],GRN2,1)
# ember on the fuse tip itself
tip=[(x,y) for y in range(5,14) for x in range(36,58) if k[y,x] in (2,3,4)]
tx,ty=max(tip,key=lambda p:(p[0],-abs(p[1]-10)))
extra+=[(tx,ty,EMB),(tx-1,ty,EMB2),(tx,ty+1,EMB),(tx-1,ty+1,EMB)]
res['bomb']=to_img(k,extra)
# ---------------- CROSSBOW
k=base_flat('crossbow');k=rm_thin(k)
for (x0,x1,y0,y1) in ((0,8,10,22),(8,13,10,17),(13,17,10,14)): k[y0:y1,x0:x1]=0
# both bow arms one pixel thicker (grown outward from the existing arm pixels), straight and with black edges
arm_up=np.zeros((64,64),bool);arm_up[8:44,52:64]=True
arm_lo=np.zeros((64,64),bool);arm_lo[43:53,3:49]=True
for reg,dirs in ((arm_up,((0,1),(1,0))),(arm_lo,((0,1),(1,0)))):
    arm=(k>=3)&reg&(k!=5)
    grow=ndi.binary_dilation(arm,structure=np.array([[0,0,0],[0,1,1],[0,1,1]],bool))&reg&(k==0)
    k[grow]=3
    op=(k>0)&reg;edge=op&~ndi.binary_erosion(op)
    k[edge&(k!=1)]=1
extra=[]
def bolt(p0,p1):
    out=[]
    n=max(abs(p1[0]-p0[0]),abs(p1[1]-p0[1]))+1
    for i in range(n):
        x=round(p0[0]+(p1[0]-p0[0])*i/(n-1));y=round(p0[1]+(p1[1]-p0[1])*i/(n-1))
        out+=[(x,y-1,BLK),(x,y,LIGHT),(x,y+1,MID),(x,y+2,BLK)]
    hx,hy=p1
    for t in range(6):
        for dy in range(-1+t//3,3-t//3): out.append((hx+t,hy+dy+t//2,MID if dy>=0 else LIGHT))
        out.append((hx+t,hy-2+t//3+t//2,BLK));out.append((hx+t,hy+3-t//3+t//2,BLK))
    return out
extra+=bolt((34,26),(52,36))+bolt((30,34),(50,44))
extra+=line([(30,30),(48,40)],EMB,1)
res['crossbow']=to_img(k,extra)
# ---------------- MACHINE: ember one level, chimney outline closed
k=base_flat('machine')
k[46:,:]=0
for (x0,x1,y0,y1) in ((54,62,12,22),(48,54,12,17)): k[y0:y1,x0:x1]=0
k[38:44,10:26]=3
for y in range(0,8):
    for x in range(40,56):
        if k[y,x]>0 and (x-40)+y*1.2<9: k[y,x]=0
op=k>0;edge=op&~ndi.binary_erosion(op)
for y in range(0,16):
    for x in range(36,60):
        if edge[y,x] and k[y,x]!=1: k[y,x]=1
extra=[]
for y in (47,48,49):
    for x in range(6,60): extra.append((x,y,DARK if y<49 else BLK))
for x in range(6,60): extra.append((x,46,LIGHT))
extra+=line([(27,38),(58,38)],EMB,1)+line([(28,39),(57,39)],EMB2,1)
res['machine']=to_img(k,extra)
# ---------------- PUMP
k=base_flat('pump');k[26:52,44:64]=0
extra=[]
def lever(p0,p1,th=4):
    (x0,y0),(x1,y1)=p0,p1;out=[]
    for x in range(x0,x1+1):
        y=round(y0+(y1-y0)*(x-x0)/max(1,x1-x0))
        out.append((x,y-2,BLK))
        for j in range(th): out.append((x,y-1+j,LIGHT if j==0 else (MID if j<th-1 else DARK)))
        out.append((x,y-1+th,BLK))
    for j in range(th+2): out.append((x1,y0+(y1-y0)-2+j,BLK)); out.append((x0,y0-2+j,BLK))
    return out
extra+=lever((0,13),(62,8))
for y in range(46,51):
    for x in range(40,62):
        c=BLK if y in (46,50) else (RUSTL if y==47 else (RUST if y==48 else RUSTD))
        extra.append((x,y,c))
for y in range(51,59):
    for x in range(59,62): extra.append((x,y,BLK))
for x in range(60,61): extra.append((x,59,BLK))
extra+=[(59,58,BLK),(61,58,BLK),(60,60,BLK)]
extra+=line([(28,30),(28,44)],EMB,1)
res['pump']=to_img(k,extra)
D='art/handoff/goblin-weapons/stills4/'
hammer=Image.open('art/handoff/goblin-weapons/boom_hammer_slab/slab_hand_64.png').convert('RGBA')
order=['hammer','crossbow','bomb','machine','pump']
sheet=Image.new('RGBA',(5*196,196),(40,46,58,255))
for i,n in enumerate(order):
    im=hammer if n=='hammer' else res[n].convert('RGBA')
    if n!='hammer': im.save(D+f'{n}_cut_64.png')
    sheet.alpha_composite(im.resize((192,192),Image.NEAREST),(i*196+2,2))
sheet.save('/tmp/trs/five2.png')
