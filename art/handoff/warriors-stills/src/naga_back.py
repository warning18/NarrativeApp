from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
im=Image.open('/home/user/NarrativeApp/art/handoff/warriors-stills/naga_a_still.png').convert('RGBA'); px=im.load(); W,Hh=im.size
def P(x,y,c):
    if 0<=x<W and 0<=y<Hh: px[x,y]=(H(c) if isinstance(c,str) else c)+(255,)
INK=(9,10,20)
def isink(p): return p[3]==0 or p[:3]==INK
A,D,G,J,Hh_= '577277','202E37','819796','394A50','A8B5B2'
# head from behind: fill the face with scales
for y in range(8,20):
    xs=[x for x in range(W) if px[x,y][3]]
    if not xs: continue
    x0,x1=xs[0],xs[-1]
    for x in range(x0+1,x1):
        if y>=18 and px[x,y][:3] in(H('7A4841'),H('341C27')): continue   # neck brown stays
        r=(y-8)
        c=A
        if (r%2==1) and (x+r//2)%2==0: c=J
        if x<=x0+2: c=G if r%2==0 else A
        if x>=x1-2: c=D if r%2==0 else J
        if x in (16,17): c=G
        P(x,y,c)
# torso: back plate instead of front plate
for y in range(24,31):
    for x in range(11,23):
        if px[x,y][:3] in (H('577277'),H('819796'),H('A8B5B2'),H('202E37'),H('394A50')) and 12<=x<=21:
            P(x,y,'7A4841')
for y in range(21,37):
    P(16,y,'341C27');P(17,y,'341C27')
for x in range(11,23):
    P(x,27,'341C27'); P(x,28,'4D2B32')
P(16,27,'AD7757');P(17,27,'AD7757');P(16,28,'AD7757');P(17,28,'AD7757')
# lower body and tail: dorsal scales instead of belly
M={'7A4841':'577277','AD7757':'577277','C09473':'819796','4D2B32':'394A50','341C27':'202E37','C7CFCC':'819796'}
for y in range(38,56):
    for x in range(W):
        r,g,b,a=px[x,y]
        if a and (r,g,b)!=INK:
            k='%02X%02X%02X'%(r,g,b)
            if k in M: P(x,y,M[k])
for y in range(38,55):
    for x in range(W):
        r,g,b,a=px[x,y]
        if a and (r,g,b)!=INK and (x+y)%4==0 and (r,g,b)==H('577277'): P(x,y,J)
# dorsal ridge down the tail centre of the main coil
for y in range(39,53):
    P(16,y,G) if px[16,y][3] and px[16,y][:3]!=INK else None
# mantle (same as the front)
B1,B2=H('394A50'),H('577277'); LI=H('819796')
def mantle_side(left):
    for y in range(20,32):
        for x in range(4,10):
            xx=x if left else 33-x
            top=20+(3 if x<=4 else 2 if x<=5 else 1 if x<=6 else 0)
            if y<top: continue
            if y>=30 and (x+y)%2: continue
            if y>=31 and x%2==0: continue
            row=(y-20)//2
            if (y-20)%2==1 and (x+row)%2==0: c='394A50'
            elif (y==top or x==4): c='819796'
            else: c='577277'
            P(xx,y,c)
    for y in range(19,33):
        for x in range(2,12):
            xx=x if left else 33-x
            if 0<=xx<W and px[xx,y][3]==0:
                for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                    a,b=xx+dx,y+dy
                    if 0<=a<W and 0<=b<Hh and px[a,b][3] and px[a,b][:3] in [H('819796'),H('577277'),H('394A50')] and 3<=(a if left else 33-a)<=10 and 20<=b<=32:
                        P(xx,y,INK);break
mantle_side(True);mantle_side(False)
im.save('/tmp/tr/naga_back.png')
b=Image.new('RGBA',(34,56),(48,46,60,255));b.alpha_composite(im)
f=Image.open('/home/user/NarrativeApp/art/handoff/warriors-stills/naga_a_hand_56_still.png').convert('RGBA'); c=Image.new('RGBA',(34,56),(48,46,60,255));c.alpha_composite(f)
s=Image.new('RGB',(34*9*2+10,56*9),(48,46,60)); s.paste(c.convert('RGB').resize((34*9,56*9),Image.NEAREST),(0,0)); s.paste(b.convert('RGB').resize((34*9,56*9),Image.NEAREST),(34*9+10,0)); s.save('/tmp/tr/nb.png')
