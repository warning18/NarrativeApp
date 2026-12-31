from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
src=Image.open('/home/user/NarrativeApp/art/pixellab-warriors/raw/troll3_A.png').convert('RGBA')
OLDB,OLDC=(101,104,78),(61,65,44)
NEWB,NEWC=(106,117,101),(66,75,62)
INK=(18,17,15)
def new(): 
    im=src.copy(); px=im.load()
    for y in range(64):
        for x in range(64):
            p=px[x,y]
            if p[3] and p[:3]==OLDB: px[x,y]=NEWB+(255,)
            elif p[3] and p[:3]==OLDC: px[x,y]=NEWC+(255,)
    return im
def P(px,x,y,c):
    if 0<=x<64 and 0<=y<64: px[x,y]=(H(c) if isinstance(c,str) else tuple(c))+(255,)
TAT=(188,198,178)   # soft pale grey-green, not white
def common(im):
    px=im.load()
    # fingers: dark lines between fingers at the bottom of each hand
    for (xs) in ((20,22),(40,42)):
        pass
    for x in (20,22,40,42):
        for y in (49,50):
            if px[x,y][3] and px[x,y][:3]==NEWB: P(px,x,y,NEWC)
    return im
# ---------- front
f=common(new()); px=f.load()
# tusks
for (x,y) in [(29,25),(29,24),(35,25),(35,24)]: P(px,x,y,'E7D5B3')
f.save('/tmp/t2/f_notat.png')
def line(px,y,x1,x2):
    for x in range(x1,x2+1):
        if px[x,y][3] and px[x,y][:3] in (NEWB,NEWC): P(px,x,y,TAT)
def arm_bands(px):
    for y in (36,38,41,43):
        line(px,y,21,25); line(px,y,39,43)
arm_bands(px)
# sun and moon on the chest (lower-left / upper-right of the strap)
for (x,y) in [(29,39),(28,39),(30,39),(29,38),(29,40),(28,38),(30,40),(28,40),(30,38)]:
    pass
MARK=["XXX..","XXXX.","XXX.X","XXXX.","XXX.."]
MARK=["X.XX.",".X..X","XXX.X",".X..X","X.XX."]
for j,row in enumerate(MARK):
    for i,ch in enumerate(row):
        if ch=="X":
            x,y=29+i,38+j
            P(px,x,y,TAT)
# cheek line
for y in (22,23,24):
    if px[27,y][:3] in (NEWB,NEWC): P(px,27,y,TAT)
f.save('/tmp/t2/troll_front3.png')
# ---------- back
b=common(new()); px=b.load()
# remove front strap, buckle and tusks (tusks were not added yet)
strap=set()
for y in range(29,44):
    for x in range(26,40):
        p=px[x,y][:3]
        if px[x,y][3] and p not in (NEWB,NEWC,INK,(28,24,30)) and p!=(49,37,33) or (px[x,y][3] and p in((68,46,50),(134,122,127))):
            pass
for y in range(30,43):
    for x in range(27,39):
        p=px[x,y][:3]
        if p in ((68,46,50),(49,37,33),(134,122,127)) and not (y>=43):
            strap.add((x,y,p))
for y in range(30,43):
    for x in range(29,37):
        if px[x,y][:3] in ((18,17,15),(28,24,30),(49,37,33),(68,46,50),(134,122,127),(38,35,50)): P(px,x,y,NEWB)
for y in range(31,43):
    xc=36-int(round((y-31)*0.7))
    for k,x in enumerate(range(xc-1,xc+1)):
        P(px,x,y,(68,46,50) if k==0 else (49,37,33))
# head: hair over the whole skull and nape
HM=(28,24,30);HL=(38,35,50);HD=INK
for y in range(18,28):
    x0=24+max(0,y-22); x1=40-max(0,y-22)
    for x in range(x0,x1+1):
        c=HM
        if (x+2*y)%5==0: c=HL
        if (x-y)%7==0: c=HD
        P(px,x,y,c)
for y in range(28,31):
    for x in range(29,36): P(px,x,y,NEWC if y==28 else NEWB)
for y in range(9,28):
    for x in range(25,40):
        if px[x,y][3] and px[x,y][:3] in (NEWB,NEWC):
            P(px,x,y,HM if (x+y)%3 else HL)
# hair tie
for x in (31,32,33): P(px,x,9,'4D2B32')
# back tattoos: spine, shoulders, arms
for y in (36,38,41,43):
    line(px,y,21,25); line(px,y,39,43)
for (x,y) in [(30,33),(29,34),(31,34),(28,35),(32,35),(29,36),(31,36),(30,37),(30,35)]:
    P(px,x,y,TAT)
for y in (32,):
    line(px,y,22,27); line(px,y,37,42)
# buckle off at the back
for y in range(43,47):
    for x in range(64):
        if px[x,y][3] and px[x,y][:3] in ((134,122,127),): P(px,x,y,(81,64,48))
b.save('/tmp/t2/troll_back3.png')
s=Image.new('RGB',(64*8*3+20,64*8),(48,46,60))
for i,im in enumerate([src,f,b]):
    bg=Image.new('RGBA',(64,64),(48,46,60,255)); bg.alpha_composite(im); s.paste(bg.convert('RGB').resize((512,512),Image.NEAREST),(i*522,0))
s.save('/tmp/t2/t3.png')
