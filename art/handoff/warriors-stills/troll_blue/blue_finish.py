from PIL import Image
import numpy as np
SRC='/home/user/NarrativeApp/art/pixellab-warriors/raw/trollblue_3.png'
im=Image.open(SRC).convert('RGBA'); a=np.array(im); H,W=a.shape[:2]
def col(x,y): return tuple(int(v) for v in a[y,x,:3]) if 0<=x<W and 0<=y<H and a[y,x,3] else None
HAIR=[(26,25,24),(30,28,27),(35,30,65),(26,28,53)]
SKIN={(133,163,243),(79,109,192),(69,97,175),(42,64,120),(56,82,151),(115,144,225),(187,202,245)}
HI1,HI2,HI3=(66,58,54),(88,78,72),(124,110,100)
IV,IV2=(232,222,196),(190,172,140)
DK=(22,30,78)
# hair: lighter interior, strands, dark outer edge
newh=a.copy()
def inner(x,y):
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
        c=col(x+dx,y+dy)
        if c is None: return False
        if c in SKIN: return False
    return True
for y in range(H):
    for x in range(W):
        c=col(x,y)
        if c in HAIR and y<=45 and inner(x,y):
            strand=(x%3==1) and (((y+(x*5)%7)%6)<3)
            newh[y,x,:3]=HI3 if strand else (HI2 if (x+y)%5==0 else HI1)
a=newh
# tusks: ivory, curving out and up from the mouth corners
def put(x,y,c): a[y,x]=(*c,255)
for (x,y,c) in [(29,30,IV),(28,29,IV),(27,28,IV),(27,27,IV),(27,26,IV2),(26,25,IV2),
                (34,30,IV),(35,29,IV),(36,28,IV),(36,27,IV),(36,26,IV2),(37,25,IV2)]: put(x,y,c)
for (x,y) in [(28,30),(26,28),(26,27),(35,30),(37,28),(37,27)]:
    if col(x,y) in SKIN or col(x,y) in HAIR: put(x,y,(60,54,46))
# bold dark tattoos: brow band, shoulders, arms, chest mark
for x in range(29,35): 
    if col(x,19) in SKIN: put(x,19,DK)
for (x,y) in [(30,17),(31,17),(32,17),(33,17),(31,16),(32,16)]:
    if col(x,y) in SKIN: put(x,y,DK)
def solid(pts):
    for (x,y) in pts:
        if col(x,y) in SKIN: put(x,y,DK)
# shoulders: filled triangles
solid([(22,33),(23,33),(24,33),(25,33),(23,34),(24,34),(25,34),(24,35),(25,35),(25,36)])
solid([(41,33),(40,33),(39,33),(38,33),(40,34),(39,34),(38,34),(39,35),(38,35),(38,36)])
# arms: two bold 2 px bands and a zigzag
for (x1,x2) in ((20,24),(39,43)):
    for y in (39,40,44,45):
        for x in range(x1,x2+1):
            if col(x,y) in SKIN: put(x,y,DK)
# chest sun-and-moon, solid dark 5x5
for j,row in enumerate(["X.XX.",".X..X","XXX.X",".X..X","X.XX."]):
    for i,ch in enumerate(row):
        if ch=="X" and col(29+i,36+j) in SKIN: put(29+i,36+j,DK)
# rim light on the outer edge of shoulders and arms
for y in range(31,53):
    xs=[x for x in range(W) if col(x,y) in SKIN]
    if not xs: continue
    L=min(xs);R=max(xs)
    for x in (L,R):
        if col(x,y) in SKIN and col(x,y)!=DK: put(x,y,(187,202,245))
Image.fromarray(a).save('/tmp/t2/troll_blue.png')
b=Image.new('RGBA',(64,64),(24,22,32,255)); b.alpha_composite(Image.fromarray(a)); b.resize((512,512),Image.NEAREST).save('/tmp/t2/blue_v.png')
