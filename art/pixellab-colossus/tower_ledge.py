# Tower plates: dusty rock ledge (top edge y 270-278) with a calm dark strip under it, drawn by code (0 gens). python3 tower_ledge.py <raw.png> <out.png> <seed>
import sys, random, numpy as np
from PIL import Image
src,dst,seed=sys.argv[1],sys.argv[2],int(sys.argv[3]);random.seed(seed)
im=np.array(Image.open(src).convert('RGB'));H,W=320,180
import os
if os.environ.get('LEDGE')=='cool':
    OUT=(14,18,28);LIT=(138,158,168);MID=(88,106,118);FACE=(56,70,84);DARK=(32,40,54);BASE=(13,17,26)
    D1=(110,130,142);D2=(74,90,104);D3=(160,180,190)
else:
    OUT=(18,14,26);LIT=(196,120,96);MID=(140,76,70);FACE=(92,48,56);DARK=(50,28,40);BASE=(20,12,22)
    D1=(170,98,82);D2=(120,64,64);D3=(214,140,110)
def put(x,y,c):
    if 0<=x<W and 0<=y<H: im[y,x]=c
ctrl=[random.choice((271,273,275,277)) for _ in range(9)]
top=[]
for x in range(W):
    f=x/(W-1)*8;i=min(7,int(f));t=f-i;t=t*t*(3-2*t)
    top.append(round(ctrl[i]*(1-t)+ctrl[i+1]*t))
# dust bank behind the ledge (irregular, two tones)
x=0;hb=[0]*W
while x<W:
    w=random.randrange(16,36);hh=random.randrange(5,12)
    for dx in range(w):
        if x+dx<W:
            e=min(dx,w-1-dx);hb[x+dx]=max(hb[x+dx],hh-(3-e)*2 if e<3 else hh)
    x+=w-random.randrange(0,6)
for x in range(W):
    t=top[x]
    for k in range(hb[x]):
        put(x,t-2-k,D3 if k>=hb[x]-2 else (D1 if k>=hb[x]-5 else D2))
# ledge: rim, face, dark; below flat calm base
for x in range(W):
    t=top[x]
    put(x,t-1,OUT);put(x,t,LIT);put(x,t+1,LIT);put(x,t+2,MID);put(x,t+3,MID)
    for y in range(t+4,t+9):put(x,y,FACE)
    for y in range(t+9,t+13):put(x,y,DARK)
    for y in range(t+13,H):put(x,y,BASE)
for _ in range(8):   # stones on the face
    cx=random.randrange(4,W-10);cy=random.randrange(max(top)+5,max(top)+8);w=random.randrange(5,10)
    for dx in range(w):put(cx+dx,cy,MID);put(cx+dx,cy+1,DARK)
for _ in range(10):  # a few loose pebbles on the rim
    x=random.randrange(3,W-3);put(x,top[x]-2,MID);put(x+1,top[x]-2,LIT)
Image.fromarray(im).save(dst)
