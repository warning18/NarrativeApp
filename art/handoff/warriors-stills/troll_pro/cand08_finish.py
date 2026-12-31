from PIL import Image,ImageDraw,ImageFont
import random
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
im=Image.open(R+'troll_pro/cand_08.png').convert('RGBA'); px=im.load()
SK={(87,114,139),(81,106,130),(56,80,105),(49,69,91),(67,90,114),(74,98,122),(38,55,76),(26,40,53)}
MID=(87,114,139);LIGHT=(112,146,176);SH=(56,80,105);DEEP=(38,55,76);INK=(1,2,6);BR=(128,164,194)
def P(x,y,c): px[x,y]=tuple(c)+(255,)
def Q(x,y): px[x,y]=(0,0,0,0)
# ---- ears: shorter, wide at the base, inner shadow, lighter upper edge
rows={19:(22,24),18:(21,24),17:(20,24),16:(19,23),15:(19,22),14:(18,20),13:(17,18)}
for y,(a,b) in rows.items():
    for x in range(a,b+1):
        for X in (x,63-x):
            c=MID
            if x>=b-0: c=SH                      # inner shadow next to the head
            P(X,y,c)
top={}
for y,(a,b) in rows.items():
    for x in range(a,b+1):
        top.setdefault(x,y); top[x]=min(top[x],y)
for x,y in top.items():
    for X in (x,63-x): P(X,y,LIGHT)              # lighter upper edge
for y,(a,b) in rows.items():
    for X in (a-1,63-(a-1)): P(X,y,INK)          # outer outline
for x,y in top.items():
    for X in (x,63-x):
        if y>0: P(X,y-1,INK)
# ---- nose: long, drooping over the mouth, dark edge both sides, wider tip
for y in range(18,24):
    P(32,y,BR); P(33,y,MID if y<20 else SH); P(31,y,DEEP); P(34,y,DEEP)
for (x,y,c) in [(32,24,MID),(33,24,SH),(31,24,DEEP),(34,24,DEEP),
                (31,25,SH),(32,25,MID),(33,25,SH),(34,25,DEEP),
                (31,26,DEEP),(32,26,SH),(33,26,SH),(34,26,DEEP),(35,26,DEEP)]: P(x,y,c)
# ---- chest mark: a small disc and a crescent, black ink
for (x,y) in [(30,33),(31,33),(29,34),(30,34),(31,34),(32,34),(29,35),(30,35),(31,35),(32,35),(30,36),(31,36),
              (35,33),(36,33),(34,34),(34,35),(35,36),(36,36)]:
    P(x,y,(6,6,9))
# ---- feet: visible toes, no black blocks
for y in range(58,64):
    for x in range(20,48):
        r,g,b,a=px[x,y]
        if a and (r+g+b<60) : Q(x,y)
        elif y>=59 and a and tuple((r,g,b)) in SK: Q(x,y)
for cx in (28,38):
    for (y,a,b) in ((59,cx-2,cx+2),(60,cx-3,cx+3),(61,cx-4,cx+4)):
        for x in range(a,b+1): P(x,y,MID if y<61 else (74,98,122))
    for x in (cx-2,cx,cx+2): P(x,61,DEEP)          # toe gaps
    for x in range(cx-4,cx+5): P(x,62,(26,40,53))   # thin sole shadow, not a black block
# ---- light edge: one shade darker, broken, upper shoulders and forearms only
LE=(120,154,184)
for y in list(range(23,34))+list(range(38,51)):
    xs=[x for x in range(64) if px[x,y][3] and px[x,y][:3] in SK]
    if not xs: continue
    for k,x in enumerate((min(xs),max(xs))):
        if (y+k)%3!=0: P(x,y,LE)
im.save(R+'troll_pro/cand_08_finished.png')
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
    for i,(n,p) in enumerate((('before (raw #8)',R+'troll_pro/cand_08.png'),('after (pass 2)',R+'troll_pro/cand_08_finished.png'))):
        c=(bg() if callable(bg) else Image.new('RGBA',(64,64),bg)); c.alpha_composite(Image.open(p).convert('RGBA'))
        s.paste(c.convert('RGB').resize((64*S,64*S),Image.NEAREST),(i*(64*S+10),20)); d.text((i*(64*S+10)+4,3),n,font=F,fill=(255,255,0))
        s.paste(c.convert('RGB'),(2*(64*S+10)+i*66,20))
    s.save(out)
sheet((24,22,32,255),R+'troll_pro/cand_08_before_after_dark.png'); sheet(stone,R+'troll_pro/cand_08_before_after_stone.png')
