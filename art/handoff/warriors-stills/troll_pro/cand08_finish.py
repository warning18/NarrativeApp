from PIL import Image,ImageDraw,ImageFont
import random
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
im=Image.open(R+'troll_pro/cand_08.png').convert('RGBA'); px=im.load()
SK={(87,114,139),(81,106,130),(56,80,105),(49,69,91),(67,90,114),(74,98,122),(38,55,76),(26,40,53)}
MID=(87,114,139);LIGHT=(112,146,176);SH=(56,80,105);DEEP=(38,55,76);INK=(1,2,6)
def P(x,y,c): px[x,y]=tuple(c)+(255,)
# ears: long, pointed, sticking out of the dreadlocks (left, then mirrored x -> 63-x)
ear=[(18,24,20),(17,23,19),(16,22,18),(15,20,17),(14,18,16),(13,16,15),(12,14,14)]  # (x0,x1,y) wide at the head, thin tip going up-out
left=[]
rows={19:(21,24),18:(19,24),17:(18,23),16:(17,21),15:(16,19),14:(15,17),13:(14,15)}
for y,(a,b) in rows.items():
    for x in range(a,b+1): left.append((x,y))
for (x,y) in left:
    for X in (x,63-x):
        P(X,y,MID)
# shading and outline of the ears
def edge(X,y,c): P(X,y,c)
for y,(a,b) in rows.items():
    for X0 in (a,):
        pass
for (x,y) in left:
    nbrs=[(x-1,y),(x,y-1),(x,y+1),(x+1,y)]
    for X in (x,63-x):
        # lower edge darker, upper edge lighter
        P(X,y,MID)
for y,(a,b) in rows.items():
    for sgn in (1,-1):
        xs=[(x if sgn==1 else 63-x) for x in range(a,b+1)]
        outer=min(xs) if sgn==1 else max(xs)
        P(outer-sgn,y,INK)
for x in range(13,16): P(x,12,INK); P(63-x,12,INK)
for y,(a,b) in rows.items():
    # inner shade next to the head
    for sgn in (1,-1):
        xs=[(x if sgn==1 else 63-x) for x in range(a,b+1)]
        inner=max(xs) if sgn==1 else min(xs)
        if y>=17: P(inner,y,SH)
# nose: long, thin, drooping to the upper lip
BR=(128,164,194)
nose=[(32,18,BR),(33,18,MID),(32,19,BR),(33,19,MID),(32,20,BR),(33,20,SH),(32,21,BR),(33,21,SH),(32,22,MID),(33,22,DEEP),(34,22,DEEP),(33,23,DEEP),(34,23,DEEP)]
for x,y,c in nose: P(x,y,c)
for y in (19,20,21): P(34,y,DEEP)
for y in (19,20,21,22): P(31,y,SH)
P(31,20,SH);P(31,21,SH)
# sun-and-moon mark in black ink, small
for j,row in enumerate(["X.XX.",".X..X","XXX.X",".X..X","X.XX."]):
    for i,ch in enumerate(row):
        if ch=="X": P(30+i,33+j,(6,6,9))
# bare feet
SKIN=(74,98,122)
for (xa,xb) in ((26,29),(37,40)):
    for y in (59,60,61):
        for x in range(xa,xb+1): P(x,y,SKIN if y<61 else MID)
    for y in (60,61): P(xa-1,y,INK);P(xb+1,y,INK)
    for x in range(xa-1,xb+2): P(x,62,INK)
    P(xa+1,61,SH);P(xa+3,61,SH)
for (x,y) in [(25,60),(25,61),(24,61),(24,62),(30,60),(30,61),(31,61),(36,60),(36,61),(35,61),(41,60),(41,61),(42,61),(42,62),(35,62),(31,62)]:
    pass
# light edge on shoulders and arms
for y in range(23,56):
    xs=[x for x in range(64) if px[x,y][3] and px[x,y][:3] in SK]
    if not xs: continue
    for x in (min(xs),max(xs)):
        P(x,y,(150,184,214))
im.save(R+'troll_pro/cand_08_finished.png')
def fig(p): i=Image.open(p).convert('RGBA'); return i
def stone():
    s=Image.new('RGBA',(64,64),(28,38,66,255)); d=ImageDraw.Draw(s); random.seed(3)
    for y in range(0,64,8):
        d.line([(0,y),(63,y)],fill=(20,28,52,255)); off=(y//8%2)*8
        for x in range(off,64,16): d.line([(x,y),(x,y+7)],fill=(20,28,52,255))
    for _ in range(120): s.putpixel((random.randrange(64),random.randrange(64)),(34,46,78,255))
    return s
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',12)
def sheet(bg,out):
    S=8
    s=Image.new('RGB',(2*(64*S+10)+64*2+20,64*S+20),(24,22,32)); d=ImageDraw.Draw(s)
    for i,(n,p) in enumerate((('before',R+'troll_pro/cand_08.png'),('after',R+'troll_pro/cand_08_finished.png'))):
        c=(bg() if callable(bg) else Image.new('RGBA',(64,64),bg)); c.alpha_composite(Image.open(p).convert('RGBA'))
        s.paste(c.convert('RGB').resize((64*S,64*S),Image.NEAREST),(i*(64*S+10),20)); d.text((i*(64*S+10)+4,3),n,font=F,fill=(255,255,0))
        s.paste(c.convert('RGB'),(2*(64*S+10)+i*66,20))
    s.save(out)
sheet((24,22,32,255),R+'troll_pro/cand_08_before_after_dark.png'); sheet(stone,R+'troll_pro/cand_08_before_after_stone.png')
