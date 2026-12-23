# Descent plate: draw a rocky ledge with roots and mist in the flat black band, and tiny ruins/mist wisps at the Titan's waist (0 gens, by code).
import numpy as np, random
from PIL import Image
random.seed(7)
im=np.array(Image.open('art/pixellab-colossus/raw/descent_s1.png').convert('RGB'))
OUT=(21,16,30);R1=(41,45,58);R2=(63,72,80);R3=(93,118,111);M1=(175,194,175);M2=(225,237,219);M0=(131,152,142)
BR=(77,43,50);BR2=(122,72,65);MOSS=(37,86,46);MOSS2=(117,167,67);BG=(16,12,22)
H,W=320,180
def put(x,y,c):
    if 0<=x<W and 0<=y<H: im[y,x]=c
# --- ledge: top edge profile
top=[0]*W;y=266
for x in range(W):
    if x%6==0: y+=random.choice((-2,-1,0,0,1,2))
    y=max(262,min(274,y));top[x]=y
# rocks: back face lit R3 line, then R2 band, then R1, then dark
for x in range(W):
    t=top[x]
    put(x,t-1,OUT);put(x,t,R3);put(x,t+1,R3);put(x,t+2,R2);put(x,t+3,R2);put(x,t+4,R2)
    for y in range(t+5,t+16):put(x,y,R1 if y<t+11 else (31,32,46))
    # cracks / stones as clusters
for _ in range(14):
    cx=random.randrange(6,W-6);cy=random.randrange(278,300);w=random.randrange(5,10)
    for dx in range(w):put(cx+dx,cy,R2);put(cx+dx,cy+1,R1)
    put(cx-1,cy,OUT);put(cx+w,cy,OUT)
# mist bank: solid soft banks (two tones) rising behind the ledge, irregular tops
x=0;ytop=[0]*W
while x<W:
    w=random.randrange(14,34);hh=random.randrange(7,15)
    for dx in range(w):
        if x+dx>=W:break
        e=min(dx,w-1-dx);hx=hh-max(0,3-e)*2 if e<3 else hh
        ytop[x+dx]=max(ytop[x+dx],hx)
    x+=w-random.randrange(0,6)
for x in range(W):
    t=top[x]-2
    for k in range(ytop[x]):
        y=t-k
        c=M1 if k>=ytop[x]-2 else (M0 if k>=ytop[x]-5 else R3)
        put(x,y,c)
# --- roots hanging over the ledge edge
for _ in range(9):
    x=random.randrange(4,W-4);t=top[x];ln=random.randrange(10,22)
    px=x
    for k in range(ln):
        px+=random.choice((0,0,0,1,-1)) if k>2 else 0
        put(px-1,t+k,OUT);put(px,t+k,BR2);put(px+1,t+k,BR);put(px+2,t+k,OUT)
        if k%5==4:put(px-1,t+k,MOSS)
    put(px,t+ln,OUT)
for _ in range(7):   # moss clumps on the ledge top
    x=random.randrange(4,W-8);t=top[x]
    for dx in range(random.randrange(3,7)):put(x+dx,top[min(W-1,x+dx)],MOSS2 if dx%2 else MOSS)
# --- tiny ruins against the waist (sit on the mist at y~244) and wisps over the waist/arm
def ruin(x,base,kind):
    if kind=='pillar':
        for y in range(base-15,base):
            put(x,y,OUT);put(x+1,y,R2);put(x+2,y,R1);put(x+3,y,OUT)
        put(x,base-15,OUT);put(x+1,base-16,OUT);put(x+2,base-16,OUT)
    elif kind=='arch':
        for y in range(base-13,base):put(x,y,R1);put(x+6,y,R1);put(x-1,y,OUT);put(x+7,y,OUT)
        for dx in range(-1,8):put(x+dx,base-14,OUT);put(x+dx,base-13,R2 if 0<=dx<=6 else OUT)
        for y in range(base-12,base-8):put(x+3,y,R1)
    else:
        for y in range(base-9,base):
            for dx in range(5):put(x+dx,y,R2 if dx<2 else R1)
        for dx in range(-1,6):put(x+dx,base-10,OUT)
        for dx in range(-1,6):put(x+dx,base,OUT)
for x,b,k in ((96,246,'pillar'),(104,247,'stub'),(138,245,'arch'),(160,247,'stub'),(60,246,'stub')):ruin(x,b,k)
for x,y,w in ((20,238,22),(70,232,26),(110,240,20),(150,230,24),(40,244,18),(128,236,14),(165,240,12)):
    for dx in range(w):
        put(x+dx,y,M1 if dx%5 else M2);put(x+dx,y+1,M0)
    for dx in range(2,w-2):put(x+dx,y-1,M1)
Image.fromarray(im).save('art/handoff/colossus/colossus_descent.png')
Image.fromarray(im).resize((360,640),Image.NEAREST).save('art/handoff/colossus/colossus_descent_x2.png')
Image.fromarray(im).resize((360,640),Image.NEAREST).crop((0,360,360,640)).save('/tmp/ledge.png')
