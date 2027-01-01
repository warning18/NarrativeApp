"""Boom Hammer slab by hand from hammer_first_11.png (the Manager's recipe): stepped broken corner, chipped striking edge, bare iron beam through the block, three flat values,
two cracks, open dark side with dry ink strokes, thinner ember slit, short rusty pipe. Output art/pixellab-goblin/raw/slab_hand.png"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
a=np.array(Image.open('art/pixellab-goblin/raw/hammer_first_11.png').convert('RGBA')).astype(int)
H,W=a.shape[:2];rng=np.random.RandomState(5)
BLK=(0,0,0);LIGHT=(163,179,186);MID=(89,100,109);DARK=(42,45,52);INK=(31,38,51);BEAMLT=(93,106,118)
out=np.zeros_like(a)
yy,xx=np.mgrid[0:H,0:W]
opaque=a[...,3]>0
lum=a[...,:3].sum(2)/3
ember=opaque&(a[...,0]>a[...,2]+60)&(a[...,1]<200)&~((a[...,0]>100)&(abs(a[...,0]-a[...,1])<40))
# handle: brown/dark pixels lower right
handle=opaque&(xx>=37)&(yy>=37)&(xx+yy>=78)
body=opaque&~handle
# --- 1. knock a corner off the far end (right/top-right), three square steps
cut=((xx>=52)&(yy<=34))|((xx>=47)&(yy<=22))|((xx>=42)&(yy<=11))
body&=~cut
# --- 2. chip the striking edge (left end) and the lower-left corner
chip=((xx<=6)&(yy>=26)&(yy<=30))|((xx<=10)&(yy>=22)&(yy<=24))|((xx<=9)&(yy>=41)&(yy<=46))|((xx>=12)&(xx<=14)&(yy>=16)&(yy<=18))
body&=~chip
# --- 3. three flat values
cls=np.zeros((H,W),int)  # 0 none 1 outline 2 light 3 mid 4 dark 5 ember
m=body
for y in range(H):
    for x in range(W):
        if not m[y,x]: continue
        r,g,b,_=a[y,x]
        if ember[y,x]: cls[y,x]=5
        elif r+g+b<30: cls[y,x]=1
        elif lum[y,x]>=135: cls[y,x]=2
        elif lum[y,x]>=62: cls[y,x]=3
        else: cls[y,x]=4
# keep only the two strongest cracks (dark pixels inside the mid plane): vertical x 34-37,y 15-39 and diagonal x 40-47,y 17-28
crack=((xx>=34)&(xx<=37)&(yy>=15)&(yy<=39))|((xx>=40)&(xx<=47)&(yy>=17)&(yy<=28))
for y in range(H):
    for x in range(W):
        if cls[y,x]==4 and not crack[y,x]:
            # dark pixel inside the mid plane stays dark only on the dark side (lower left / bottom): y>=41 and x<=32
            if not ((y>=41 and x<=33) or (x<=6 and y>=33)): cls[y,x]=3
col={1:BLK,2:LIGHT,3:MID,4:DARK}
img=np.zeros((H,W,4),int)
for y in range(H):
    for x in range(W):
        c=cls[y,x]
        if c in col: img[y,x]=(*col[c],255)
        elif c==5: img[y,x]=(*a[y,x][:3],255)
# ember slit one pixel thinner: drop the ember pixel that has another ember pixel directly above it
em=(cls==5)
for y in range(H):
    for x in range(W):
        if em[y,x] and y>0 and em[y-1,x]: img[y,x]=(*MID,255)
# --- 4. outline new cut edges (black), then open the dark-side outline
op=img[...,3]>0
edge=op&~ndi.binary_erosion(op,structure=np.ones((3,3)),border_value=0)
for y in range(H):
    for x in range(W):
        if edge[y,x] and tuple(img[y,x][:3])!=BLK and not (cls[y,x]==5): img[y,x]=(0,0,0,255)
# --- 5. the beam: near-black, 5 px thick, one light side, through the block
def beam(p0,p1,th=6):
    (x0,y0),(x1,y1)=p0,p1
    d=np.array([x1-x0,y1-y0],float);L=np.hypot(*d);d/=L;n=np.array([-d[1],d[0]])
    cells=[]
    for y in range(H):
        for x in range(W):
            v=np.array([x-x0,y-y0],float);t=v@d;s=v@n
            if 0<=t<=L and abs(s)<=th/2: cells.append((x,y,s,t))
    return cells
# outer part (lower right): from the block face to the canvas corner; stub (upper left) 5-6 px beyond the block
for (x,y,s,t) in beam((38,37),(63,62)):
    img[y,x]=(*INK,255) if s>-1.9 else (*BEAMLT,255)   # lit side = the upper-right? light from the upper left
for (x,y,s,t) in beam((15,14),(9,8)):
    img[y,x]=(*INK,255) if s<1.9 else (*BEAMLT,255)
# --- 6. the pipe: short, rusty, from the back of the block
RL=(192,114,59);RM=(150,71,19);RD=(114,44,8)
for i in range(8):
    x=46+i;y=31-i//3
    img[y,x]=(*RL,255);img[y+1,x]=(*RM,255);img[y+2,x]=(*RD,255)
    img[y-1,x]=(0,0,0,255) if i not in (1,) else img[y-1,x]
    img[y+3,x]=(0,0,0,255)
img[31-2:31+4,54]=(0,0,0,255)
# --- 7. dark side: open the black outline in runs, then 6 dry ink strokes that trail off
op=img[...,3]>0
dside=[(x,y) for y in range(H) for x in range(W) if tuple(img[y,x][:3])==BLK and img[y,x,3] and ((y>=38 and x<=34) or (x<=5 and y>=30))]
run=0
for (x,y) in sorted(dside,key=lambda t:(t[0]+t[1])):
    if run>0: run-=1;img[y,x]=(*DARK,255) if rng.rand()<.6 else (0,0,0,0);continue
    if rng.rand()<.16: run=rng.randint(2,5)
for (x0,y0,ln) in ((4,48,7),(10,52,9),(17,55,8),(24,56,6),(30,53,5),(2,40,5)):
    for i in range(ln):
        x=x0-i;y=y0+i//1
        if 0<=x<W and 0<=y<H and img[y,x,3]==0 and (i%3!=2):
            img[y,x]=(58,66,77,255) if i<ln-2 else (*DARK,255)
Image.fromarray(img.astype('uint8')).save('art/pixellab-goblin/raw/slab_hand_a.png')
np.save('/tmp/trs/slab_cls.npy',cls)
