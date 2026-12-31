from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
im=Image.open('/tmp/t2/widened.png').convert('RGBA'); px=im.load(); W,Hh=im.size
def P(x,y,c):
    if 0<=x<W and 0<=y<Hh: px[x,y]=(H(c) if isinstance(c,str) else tuple(c))+(255,)
INK=(10,8,7)
def isink(p): return p[3]==0 or p[0]+p[1]+p[2]<90
# skin: darker, greyer
for y in range(Hh):
    for x in range(W):
        r,g,b,a=px[x,y]
        if a and g>r+4 and g>b+4 and g>50: px[x,y]=(int(r*0.86),int(g*0.86),int(b*0.88),255)
M=(99,111,93);S=(56,63,52);L=(106,119,100)
# eyes: calm, half lowered, pale gold
for (x,y) in [(27,20),(27,21),(36,20),(36,21),(26,20),(26,21),(37,20),(37,21)]:
    r,g,b,a=px[x,y]
    if a and not isink(px[x,y]): P(x,y,S)
for y in (21,):
    for x in (28,29,34,35): P(x,y,'E6CD82')
for x in (28,29,34,35): P(x,20,INK)
# torso bare, flattened
for y in range(33,43):
    for x in range(27,38):
        c=M
        if x==27: c=L
        if x>=36: c=S
        P(x,y,c)
for y in range(33,36): P(32,y,S)
for x in list(range(28,32))+list(range(33,37)): P(x,37,S)
# tattoos (pale pattern, 2 px high)
PALE='C7CFCC'
def tat(y,x1,x2,px_ok=None):
    for x in range(x1,x2+1):
        if (x-x1)%2==0: P(x,y,PALE)
        else: P(x,y+1,PALE)
        if (x-x1)%4==1: P(x,y,PALE)
tat(33,28,36); tat(39,28,36)
# little chevrons between
for (x,y) in [(30,35),(31,36),(32,35),(33,36),(34,35)]: pass
for (x1,x2) in ((21,24),(39,42)):
    tat(36,x1,x2); tat(41,x1,x2)
for (x1,x2) in ((21,25),(38,42)):
    tat(32,x1,x2)
# hide baldric across the chest (left shoulder to right hip)
for y in range(32,43):
    xc=28+int(round((y-32)*0.85))
    for k,x in enumerate(range(xc-1,xc+2)):
        if 27<=x<=37:
            c=H('4D2B32')
            if k==0: c=H('7A4841')
            if k==2: c=H('341C27')
            P(x,y,c)
# buckle
for y in range(40,50):
    for x in range(W):
        r,g,b,a=px[x,y]
        if a and r>200 and g>200 and b<60: P(x,y,'AD7757')
# fists
for (xo,ox,dirn) in ((21,20,-1),(42,43,1)):
    pass
# left fist
for y in range(46,50): P(20,y,S if y<49 else S)
for y in range(47,50): P(19,y,INK)
P(19,46,INK)
for x in range(20,25): P(x,50,M)
for x in range(19,26): P(x,51,INK)
P(19,50,INK);P(25,50,INK)
# right fist
for y in range(46,50): P(43,y,S)
for y in range(47,50): P(44,y,INK)
P(44,46,INK)
for x in range(39,44): P(x,50,M)
for x in range(38,45): P(x,51,INK)
P(38,50,INK);P(44,50,INK)
# hair knot
for (x,y) in [(31,7),(32,7),(33,7),(31,8),(32,8),(33,8)]: P(x,y,(40,39,46) if (x+y)%2 else (28,27,32))
for (x,y) in [(30,7),(30,8),(34,7),(34,8),(31,6),(32,6),(33,6)]: P(x,y,INK)
im.save('/tmp/t2/troll_b3.png')
b=Image.new('RGBA',(64,64),(48,46,60,255));b.alpha_composite(im);b.resize((512,512),Image.NEAREST).save('/tmp/t2/v3.png');print(im.getbbox())
