import sys,os;os.chdir('/home/user/NarrativeApp');sys.path.insert(0,'art/pixellab-goblin')
from cut4 import *
import numpy as np
EMB=(255,140,20);EMB2=(255,190,60);GRN=(150,210,60);GRN2=(90,150,40)
res={}
# ---------------- crossbow
k=base_flat('crossbow');k=rm_thin(k)
for (x0,x1,y0,y1) in ((0,8,10,22),(8,13,10,17),(13,17,10,14)): k[y0:y1,x0:x1]=0
extra=[]
d=np.array([23,12.0]);d/=np.hypot(*d);n=np.array([d[1],-d[0]])
def shaft(i,colr):
    a=np.array([30,26.0])+n*2*i
    return [(int(round((a+d*t)[0])),int(round((a+d*t)[1])),colr) for t in range(27)]
for i,c in ((3,LIGHT),(2,BLK),(1,LIGHT),(0,BLK),(-1,LIGHT)): extra+=shaft(i,c)
for i in (3,1,-1):
    a=np.array([30,26.0])+n*2*i+d*27
    for t in range(4): p=a+d*t;extra.append((int(round(p[0])),int(round(p[1])),DARK))
extra+=line([(30,29),(53,41)],EMB,1)
res['crossbow']=to_img(k,extra)
# ---------------- bomb
k=base_flat('bomb')
# knock the corners off in big facets: top-left, top-right, (bottom corners stay: wider at the base)
for (x0,x1,y0,y1) in ((4,11,14,22),(4,8,22,27),(49,57,14,22),(53,57,22,26),(4,9,14,17)): k[y0:y1,x0:x1]=0
# remove the patch plate (bolted) and its area: fill with mid + a dark facet line, keep a short bare carry bar
k[30:49,40:52]=3;k[36:38,40:52]=2
# crack: a green poison line, the fuse keeps the only ember
extra=line([(12,16),(16,21),(14,26),(18,31)],GRN,1)+line([(13,16),(17,21),(15,26),(19,31)],GRN2,1)
extra+=[(52,11,EMB),(53,11,EMB2),(52,10,EMB),(51,12,EMB)]
res['bomb']=to_img(k,extra)
# ---------------- machine
k=base_flat('machine')
k[46:,:]=np.where(np.arange(64)[None,:]>=0,0,0)[:k[46:,:].shape[0]]    # no feet
# one corner missing (top-right of the box) in steps
for (x0,x1,y0,y1) in ((54,62,12,22),(48,54,12,17)): k[y0:y1,x0:x1]=0
# fill the dark slot on the left
k[38:44,10:26]=3
# chimney taller and broken: cut its top diagonally
for y in range(0,8):
    for x in range(40,56):
        if k[y,x]>0 and (x-40)+y*1.2<9: k[y,x]=0
extra=[]
# two bare iron beams lying under it as sledges
for y in (47,48,49): 
    for x in range(6,60): extra.append((x,y,DARK if y<49 else BLK))
for x in range(6,60): extra.append((x,46,LIGHT))
# fire slit longer
extra+=line([(38,38),(58,37)],EMB,1)+line([(40,39),(56,38)],EMB2,1)+line([(27,40),(38,38)],EMB,1)
res['machine']=to_img(k,extra)
# ---------------- pump
k=base_flat('pump')
k[26:52,44:64]=0     # old nozzle
extra=[]
# lever across the top, much longer than the column
extra+=line([(0,12),(63,6)],BLK,4)+line([(0,13),(63,7)],DARK,2)+line([(0,12),(63,6)],LIGHT,1)
# nozzle lower and longer, no glow, a hang of black ink
for y in range(46,51):
    for x in range(40,62):
        c=BLK if y in (46,50) else (RUSTL if y==47 else (RUST if y==48 else RUSTD))
        extra.append((x,y,c))
for (x,y) in ((58,51),(58,52),(58,53),(61,51),(61,52),(61,53),(61,54),(61,55),(55,51),(55,52)): extra.append((x,y,BLK))
# ember thin in the column
extra+=line([(28,30),(28,44)],EMB,1)
res['pump']=to_img(k,extra)
D='art/handoff/goblin-weapons/stills4/'
hammer=Image.open('art/handoff/goblin-weapons/boom_hammer_slab/slab_hand_64.png').convert('RGBA')
order=['hammer','crossbow','bomb','machine','pump']
sheet=Image.new('RGBA',(5*196,196+80),(40,46,58,255))
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from build import resample
for i,n in enumerate(order):
    im=hammer if n=='hammer' else res[n].convert('RGBA')
    if n!='hammer': im.save(D+f'{n}_cut_64.png')
    sheet.alpha_composite(im.resize((192,192),Image.NEAREST),(i*196+2,2))
    sheet.alpha_composite(resample(im,16,16).resize((64,64),Image.NEAREST),(i*196+66,200))
    if n!='hammer': resample(im,16,16).save(D+f'{n}_cut_16_rough.png')
sheet.save(D+'five_cut_64_and_16.png')
