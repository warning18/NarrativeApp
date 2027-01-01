"""Shaft crushing: close the pit with floor in the plate's own perspective (vanishing point about (213,378)): texture of the lit slabs on the left carried over with a shift,
lit/shadow split continued, radial diagonal joints, the two horizontal joints carried on, broken. Input is the ORIGINAL plate."""
import numpy as np
from PIL import Image
a=np.array(Image.open('art/pixellab-tower30/raw/shaft_crush.png').convert('RGB'))
b=a.copy();H,W=a.shape[:2]
LIT=(129,151,150);SH=(37,58,94);JD=(23,32,56);JM=(87,114,119);ST=(60,94,139)
rng=np.random.RandomState(12)
def yt(x): return 460-0.27*x        # lit / shadow boundary
Y0,Y1,X1=395,519,310
def lit_src(x,y):  # texture source: the lit floor on the left, tiled, rows unchanged
    xs=x-125 if x<270 else x-250
    return a[y,max(20,min(145,xs))]
for y in range(Y0,Y1):
    for x in range(140,X1):
        if x<150+(519-y)*0.545-2: continue
        if y<yt(x)-1: b[y,x]=SH
        else:
            c=lit_src(x,y)
            if tuple(c)==SH or tuple(c)==JD: c=np.array(LIT)     # joints of the source are redrawn below
            b[y,x]=c
# horizontal joints carried on (broken): rows 462 and 497, 2 px in the plate's joint colours
for y,xa in ((462,178),(497,155)):
    x=xa
    while x<X1:
        seg=rng.randint(14,40);gap=rng.randint(0,5) if x>xa else 0
        for xx in range(x+gap,min(X1,x+seg)):
            if y>=yt(xx): b[y,xx]=JD;b[y+1,xx]=JM
        x+=seg+gap
# radial joints from the vanishing point (213,378) through the slab edges at row 519
def radial(xb,yb=519,col=JD):
    vx,vy=213,378
    for y in range(max(Y0,int(yt(xb))),yb):
        x=int(round(vx+(xb-vx)*(y-vy)/(yb-vy)))
        if 150+(519-y)*0.545<=x<X1-1 and y>=yt(x)+2 and rng.rand()>0.06: b[y,x]=col;b[y,x+1]=JM
def joint(xb,ya,yb):
    # one short joint inside a slab row, pointing at the vanishing point, broken edges
    vx,vy=213,378
    for y in range(ya,yb):
        x=int(round(vx+(xb-vx)*(y-vy)/(519-vy)))
        if y>=yt(x)+2 and rng.rand()>0.12 and 150+(519-y)*0.545<=x<X1-2: b[y,x]=JD;b[y,x+1]=JM
joint(262,410,460)   # row A (rows 395-462)
joint(236,466,495)   # row B, staggered
joint(290,501,517)   # row C
# crack and wear copied from the neighbouring slabs: a few blue flecks
for _ in range(45):
    y=rng.randint(430,515);x=rng.randint(160,300)
    if y>=yt(x)+4 and tuple(b[y,x])==LIT: b[y,x:x+rng.randint(2,7)]=ST
# the row where the pit ended: replace the dark front edge by the slab joint
b[517:520,150:X1]=np.array(LIT)
for x in range(150,X1):
    if x<150+0: pass
pass
# far-right drop: dark crack
b[Y0:Y1,308:311]=JD;b[Y0:Y1,311:313]=SH
for y in range(395,402):
    for x in range(195,250):
        if b[y,x].sum()<300: b[y,x]=LIT
Image.fromarray(b).save('art/pixellab-tower30/raw/shaft_crush_flat2.png')
Image.fromarray(b).crop((0,380,360,640)).resize((720,520),Image.NEAREST).save('/tmp/trs/sc5.png')
