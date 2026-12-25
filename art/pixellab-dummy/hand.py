"""Hand-built straw practice dummy, 48x48, front view, by code (0 gens): wide rope-tied body, round burlap head,
one straight horizontal pole for arms, a thick post in a small cross of planks, straw at the neck, arm ends and waist."""
import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); S1=H('F2C14E'); S2=H('E8C170'); S3=H('DE9E41'); S4=H('BE772B')
T1=H('D7B594'); T2=H('C09473'); T3=H('AD7757'); T4=H('7A4841'); T5=H('4D2B32')
W1=H('884B2B'); W2=H('602C2C'); W3=H('4D2B32'); W0=H('BE772B')
a=np.zeros((48,48,4),np.uint8)
def rect(x0,y0,x1,y1,c): a[y0:y1+1,x0:x1+1]=c
def ell(cx,cy,rx,ry,c):
    for y in range(48):
        for x in range(48):
            if ((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2<=1: a[y,x]=c
def px(pts,c):
    for x,y in pts: a[y,x]=c
def lit(region,light,dark):
    # light top-left rim, dark bottom-right rim, on pixels of the given colours inside region
    x0,y0,x1,y1=region; al=a[...,3]>0
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            if not al[y,x]: continue
            if not al[y-1,x] or not al[y,x-1]: a[y,x]=light
            elif not al[y+1,x] or not al[y,x+1]: a[y,x]=dark
# --- the post and the planks (drawn first, the body covers the top)
rect(21,33,27,41,W1); rect(21,33,22,41,W0); rect(26,33,27,41,W2)          # thick post
rect(11,41,36,43,W2); rect(11,41,36,41,W1); rect(11,43,36,43,W3)         # the plank across the ground
rect(17,43,30,44,W3); rect(17,43,30,43,W2)                                # the plank crossing it, nearer us
px([(24,36),(24,37),(25,38)],W3)
# --- the pole (arms): one straight horizontal pole
rect(6,22,41,24,W1); rect(6,22,41,22,W0); rect(6,24,41,24,W2)
# --- the body: a wide stuffed sack tied with rope
for y in range(19,35):
    t=(y-19)/15; hw=int(8+4*np.sin(min(1,t*1.6)*1.57)-3*max(0,t-0.75)*4)
    rect(24-hw,y,24+hw-1,y,T3)
for y in range(19,35):
    row=np.where(a[y,:,3]>0)[0]
    # keep only body columns (not the pole/post): body is between 11..37
    xs=[x for x in row if 10<=x<=38 and tuple(a[y,x])==T3]
    if xs: a[y,min(xs):min(xs)+2]=T2; a[y,max(xs)-1:max(xs)+1]=T4
# rope bands
for y,c in ((19,T1),(27,T1),(33,T1)):
    xs=[x for x in range(48) if tuple(a[y,x]) in (T2,T1,T3,T4)]
    for x in xs: a[y,x]=T1 if (x%3) else T4
# --- the head: a round burlap head
ell(24,10,7.2,7.4,T2); 
for y in range(2,18):
    for x in range(16,33):
        if tuple(a[y,x])==T2:
            if (x+y)<(24+10-3): a[y,x]=T1
            elif (x+y)>(24+10+6): a[y,x]=T3
px([(21,7),(22,7),(23,8),(26,12),(27,13),(28,13)],T4)                      # stitches/seam marks on the sack
# --- straw: at the neck, the arm ends, the waist
def tuft(cx,cy,n,dirx,diry,w=4,c1=S1,c2=S2,c3=S3):
    for i in range(n):
        ox=(i-n//2)*(1 if w>1 else 0); 
        for k in range(3+(i%2)):
            x=cx+ox+dirx*k+(1 if (i+k)%3==0 else 0); y=cy+diry*k+(i%2)
            if 0<=x<48 and 0<=y<48: a[y,x]=c1 if k<2 else c2
for (cx,cy) in ((22,18),(26,18)): px([(cx,cy),(cx,cy-1),(cx+1,cy-1),(cx-1,cy)],S1)
px([(20,17),(21,16),(21,17),(22,16),(24,16),(25,17),(26,16),(27,16),(28,17),(29,17)],S2)
px([(19,18),(20,18),(21,18),(27,18),(28,18),(29,18),(18,18),(30,18)],S1)
for x0,dx in ((5,-1),(42,1)):                                               # arm ends
    for i,(yy) in enumerate((20,21,22,23,24,25,26)):
        L=3+(i%3); 
        for k in range(L):
            x=x0+dx*k
            if 0<=x<48: a[yy,x]=S1 if k<L-1 else S3
for x in (14,17,20,28,31,34):                                               # the waist
    for k in range(3): 
        y=34+k
        if (x+k)%2==0 or k==0: a[y,x]=S1 if k<2 else S3
rect(18,34,30,34,S2)
for x in range(17,32):
    for y in (17,18):
        if (x+y)%2==0 or y==18: a[y,x]=S1 if x%2 else S2
for x in range(16,33,2): a[16,x]=S3 if x%4==0 else S2
for x in range(15,34):
    for y in (34,35):
        if (x+y)%2==0 or y==34: a[y,x]=S1 if x%3 else S3
# --- sword cuts
for (x,y) in ((18,22),(19,23),(20,24),(21,25),(19,28),(20,29),(21,30)): a[y,x]=INK
for (x,y) in ((17,22),(18,23),(19,24)): a[y,x]=T1
for (x,y) in ((29,5),(28,6),(27,7)): a[y,x]=INK
px([(29,6),(28,7)],T4)
for (x,y) in ((31,27),(30,28),(29,29)): a[y,x]=INK
# light and outline
lit((10,17,38,34),T1,T4); lit((5,21,42,25),W0,W2)
al=a[...,3]>0; pad=np.pad(al,1); ring=np.zeros_like(pad)
for dx,dy in((1,0),(-1,0),(0,1),(0,-1)): ring|=np.roll(np.roll(pad,dx,1),dy,0)
ring&=~pad; ring=ring[1:-1,1:-1]; a[ring]=INK
Image.fromarray(a).save('art/handoff/practice-dummy/dummy_H_south.png')
