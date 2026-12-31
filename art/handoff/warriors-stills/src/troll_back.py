from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
im=Image.open('/tmp/t2/troll_b3.png').convert('RGBA'); px=im.load(); W,Hh=im.size
def P(x,y,c):
    if 0<=x<W and 0<=y<Hh: px[x,y]=(H(c) if isinstance(c,str) else tuple(c))+(255,)
INK=(10,8,7)
def isink(p): return p[3]==0 or p[0]+p[1]+p[2]<90
M=(99,111,93);S=(56,63,52);L=(106,119,100)
HD=(28,27,32);HM=(40,39,46);HL=(54,53,63)
# head from behind: hair over the whole skull and nape
for y in range(11,28):
    x0=26+max(0,y-23); x1=38-max(0,y-23)
    for x in range(x0,x1+1):
        if isink(px[x,y]) and (x in(x0,x1) or y<=11): continue
        c=HM
        if (x+2*y)%5==0: c=HL
        if (x-y)%7==0: c=HD
        P(x,y,c)
    if y>=24:
        P(x0-1,y,INK) if True else None; P(x1+1,y,INK)
for y in range(28,32):
    for x in range(28,37):
        if not isink(px[x,y]) or True:
            if px[x,y][3] and not (px[x,y][:3]==INK): P(x,y,M if y>28 else S)
for x in range(27,38): P(x,28,INK) if px[x,28][3]==0 else None
for y in range(29,32):
    for x in range(29,36): P(x,y,M if y>29 else S)
# hair tie under the knot
for x in (31,32,33): P(x,9,'4D2B32')
# back: flatten, spine, tattoos
for y in range(33,43):
    for x in range(27,38):
        c=M
        if x==27: c=L
        if x>=36: c=S
        P(x,y,c)
for y in range(33,43): P(32,y,S)
for y in range(36,40):
    P(29,y,S); P(35,y,S)       # shoulder blades hint
PALE='C7CFCC'
def tat(y,x1,x2):
    for x in range(x1,x2+1):
        if (x-x1)%2==0: P(x,y,PALE)
        else: P(x,y+1,PALE)
        if (x-x1)%4==1: P(x,y,PALE)
tat(33,28,36); tat(39,28,36)
for (x1,x2) in ((21,24),(39,42)):
    tat(36,x1,x2); tat(41,x1,x2)
for (x1,x2) in ((21,25),(38,42)):
    tat(32,x1,x2)
for y in (35,37,41,42):   # spine pattern
    P(32,y,PALE)
# baldric seen from behind (mirrored)
for y in range(32,43):
    xc=36-int(round((y-32)*0.85))
    for k,x in enumerate(range(xc-1,xc+2)):
        if 27<=x<=37:
            c=H('4D2B32')
            if k==2: c=H('7A4841')
            if k==0: c=H('341C27')
            P(x,y,c)
# belt: no buckle at the back
for y in range(43,47):
    for x in range(W):
        r,g,b,a=px[x,y]
        if a and (r,g,b)==H('AD7757'): P(x,y,H('4D2B32'))
im.save('/tmp/t2/troll_back.png')
b=Image.new('RGBA',(64,64),(48,46,60,255));b.alpha_composite(im)
f=Image.open('/tmp/t2/troll_b3.png').convert('RGBA'); a=Image.new('RGBA',(64,64),(48,46,60,255));a.alpha_composite(f)
s=Image.new('RGB',(64*8*2+10,64*8),(48,46,60)); s.paste(a.convert('RGB').resize((512,512),Image.NEAREST),(0,0)); s.paste(b.convert('RGB').resize((512,512),Image.NEAREST),(522,0)); s.save('/tmp/t2/bk.png'); print(im.getbbox())
