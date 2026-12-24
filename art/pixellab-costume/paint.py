"""Costume characters painted by code on a chibi base body (street bandit, profile facing west), then (optionally) shaded by image-to-image.
python3 art/pixellab-costume/paint.py 1a|2a|3a   -> art/pixellab-costume/paint/<id>.png (64x64)"""
import sys,os,math,random
from PIL import Image
def hx(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=hx('090A14');WHITE=hx('E7EBE9');CREAM=hx('FFF6E0');BONE=hx('E7D5B3')
OX,OY=8,12     # base placement on the 64 canvas
class Cv:
    def __init__(s,base):
        s.im=Image.new('RGBA',(64,64),(0,0,0,0));s.im.alpha_composite(base,(OX,OY));s.px=s.im.load()
    def p(s,x,y,c):
        X,Y=x+OX,y+OY
        if 0<=X<64 and 0<=Y<64:s.px[X,Y]=c
    def g(s,x,y):
        X,Y=x+OX,y+OY;return s.px[X,Y] if 0<=X<64 and 0<=Y<64 else (0,0,0,0)
    def rect(s,x0,y0,x1,y1,c):
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):s.p(x,y,c)
    def line(s,x0,y0,x1,y1,c):
        n=max(abs(x1-x0),abs(y1-y0)) or 1
        for i in range(n+1):s.p(round(x0+(x1-x0)*i/n),round(y0+(y1-y0)*i/n),c)
    def clear(s,x0,y0,x1,y1):s.rect(x0,y0,x1,y1,(0,0,0,0))
def isskin(p):
    r,g,b,a=p
    return a>0 and r>g>b and r>120 and r-b>35
def lum(p):return p[0]*3+p[1]*5+p[2]*2
def remap_skin(cv,ramp):
    pts=[(x,y) for y in range(-12,48) for x in range(-8,56) if isskin(cv.g(x,y))]
    ls=sorted(lum(cv.g(x,y)) for x,y in pts)
    if not ls:return
    q1,q2=ls[len(ls)//3],ls[2*len(ls)//3]
    for x,y in pts:
        l=lum(cv.g(x,y));cv.p(x,y,ramp[0] if l<=q1 else (ramp[1] if l<=q2 else ramp[2]))
def remap_cloth(cv,table,y0=18,y1=48):
    for y in range(y0,y1):
        for x in range(-8,56):
            p=cv.g(x,y)
            if p[3]==0 or isskin(p):continue
            if p[:3]==(0,0,0) or lum(p)<150:cv.p(x,y,INK);continue
            # nearest table entry by luminance
            l=lum(p)
            for thr,c in table:
                if l<=thr:cv.p(x,y,c);break
def load_base(n='street_bandit'):
    return Image.open(f'assets/visuals/fighters/{n}_idle_west.png').convert('RGBA')
def finish(cv,id_):
    os.makedirs('art/pixellab-costume/paint',exist_ok=True);cv.im.save(f'art/pixellab-costume/paint/{id_}.png')
    bg=Image.new('RGBA',cv.im.size,(40,50,50,255));bg.alpha_composite(cv.im);bg.resize((512,512),Image.NEAREST).save(f'/tmp/paint_{id_}.png')
SK=[hx('4D2B32'),hx('7A4841'),hx('AD7757')]       # deep brown, lighter rim = 884B2B drawn on lit edges
SKL=hx('884B2B')
def curve(cv,pts,c,c2=None,w=1):
    for (x0,y0),(x1,y1) in zip(pts,pts[1:]):
        n=max(abs(x1-x0),abs(y1-y0)) or 1
        for i in range(n+1):
            x=round(x0+(x1-x0)*i/n);y=round(y0+(y1-y0)*i/n)
            cv.p(x,y,c)
            for k in range(1,w):cv.p(x,y+k,c2 or c)
def p1a():
    cv=Cv(load_base())
    # the hair becomes skin (back of the head) below the brow; above it the hat takes over
    for y in range(0,20):
        for x in range(10,40):
            q=cv.g(x,y)
            if q[3]>0 and not isskin(q) and q[:3]!=(0,0,0) and lum(q)<500 and (y<11 or x>=26):cv.p(x,y,hx('7A4841') if y>=11 else (0,0,0,0))
    remap_skin(cv,SK)
    for y in range(11,19):
        for x in range(26,33):
            if cv.g(x,y)[3]>0 and cv.g(x,y)[:3]!=(0,0,0) and not isskin(cv.g(x,y)):cv.p(x,y,hx('4D2B32'))
    remap_cloth(cv,[(230,hx('0F1118')),(330,hx('151D28')),(430,hx('202E37')),(9999,hx('394A50'))],y0=18)
    # hat: tall black cylinder, flat top, straight sides, red band at its base, 7 separate shells, one flower of four
    HX0,HX1,HT,HB=16,31,-4,10
    for y in range(HT,HB+1):
        for x in range(HX0,HX1+1):
            c=hx('151D28')
            if x<=HX0+1:c=hx('202E37')
            if x>=HX1-1:c=hx('090A14')
            cv.p(x,y,c)
    for x in range(HX0,HX1+1):cv.p(x,HT,hx('394A50'));cv.p(x,HT+1,hx('202E37'))
    cv.rect(HX0-1,HT,HX0-1,HB,INK);cv.rect(HX1+1,HT,HX1+1,HB,INK);cv.rect(HX0,HT-1,HX1,HT-1,INK);cv.rect(HX0-1,HB+1,HX1+1,HB+1,INK)
    cv.rect(HX0,HB-2,HX1,HB,hx('A53030'));cv.rect(HX0,HB,HX1,HB,hx('752438'))
    for (x,y) in [(18,-2),(22,0),(26,-2),(29,1),(19,4),(23,6),(27,4)]:
        cv.p(x,y,CREAM);cv.p(x+1,y,WHITE);cv.p(x,y+1,hx('A8B5B2'));cv.p(x+1,y+1,hx('819796'))
    for (x,y) in [(23,2),(25,2),(24,1),(24,3)]:cv.p(x,y,CREAM)
    cv.p(24,2,hx('A53030'))
    # one solid white band across the eyes, white marks on lip and chin
    for x in range(16,26):cv.p(x,12,WHITE);cv.p(x,13,WHITE)
    cv.p(19,13,hx('090A14'));cv.p(20,13,hx('090A14'))
    cv.p(17,17,WHITE);cv.p(18,17,WHITE);cv.p(19,19,WHITE);cv.p(20,19,WHITE)
    # thick red beads round the neck
    for i,x in enumerate(range(17,29)):
        cv.p(x,20,hx('CF573C') if i%2==0 else hx('A53030'));cv.p(x,21,hx('A53030') if i%2==0 else hx('752438'))
    for x in (19,22,25):cv.p(x,22,hx('A53030'));cv.p(x,23,hx('752438'))
    # long red ribbons flying from the wrist (continuous strands, 2 px)
    curve(cv,[(28,33),(32,31),(37,30),(42,33),(45,37)],hx('A53030'),hx('752438'),2)
    curve(cv,[(28,34),(32,35),(37,38),(41,42),(43,46)],hx('CF573C'),hx('A53030'),2)
    curve(cv,[(28,32),(31,28),(35,25),(39,25),(42,28)],hx('A53030'),hx('752438'),2)
    # thin curved blade (light steel) in the hand, dark hilt and guard
    curve(cv,[(23,34),(19,31),(15,27),(12,22),(11,17)],hx('E7EBE9'),hx('819796'),2)
    curve(cv,[(25,36),(24,35)],hx('4D2B32'),None,1);cv.p(23,34,hx('A8B5B2'));cv.p(25,34,hx('A8B5B2'))
    finish(cv,'1a')
def p2a():
    cv=Cv(load_base('den_bouncer'))
    cv.clear(8,0,40,2)
    remap_skin(cv,SK)
    # hair and beard to near-black
    for y in range(0,16):
        for x in range(8,40):
            q=cv.g(x,y)
            if q[3]>0 and not isskin(q) and q[:3]!=(0,0,0) and lum(q)<520 and not (y>=15):cv.p(x,y,hx('151D28') if lum(q)<330 else hx('202E37'))
    # shirt, vest, trousers: darker
    remap_cloth(cv,[(230,hx('0F1118')),(330,hx('151D28')),(450,hx('202E37')),(9999,hx('394A50'))],y0=26)
    # blue cloth over ONE shoulder (the pale sleeve), bold black and red pattern
    for y in range(14,27):
        for x in range(22,36):
            q=cv.g(x,y)
            if q[3]>0 and not isskin(q) and q[:3]!=(0,0,0) and lum(q)>420:
                c=hx('73BED3') if lum(q)>900 else (hx('4F8FBA') if lum(q)>760 else hx('3C5E8B'))
                if (x+y)%6==0 or (x-y)%6==0:c=hx('090A14')
                if y in (19,23):c=hx('A53030')
                cv.p(x,y,c)
    # the hat: a very wide flat red slab, straight edges like a plank, on a red headband with one shell
    for y in range(-2,3):
        for x in range(5,34):
            c=hx('A53030')
            if y==-2:c=hx('CF573C')
            if y>=1:c=hx('752438')
            cv.p(x,y,c)
    cv.rect(4,-2,4,2,INK);cv.rect(34,-2,34,2,INK);cv.rect(5,-3,33,-3,INK);cv.rect(5,3,33,3,INK)
    cv.rect(16,3,30,4,hx('A53030'));cv.rect(16,4,30,4,hx('752438'));cv.rect(15,3,15,4,INK);cv.rect(31,3,31,4,INK)
    cv.p(17,4,CREAM);cv.p(18,4,WHITE);cv.p(17,5,hx('A8B5B2'));cv.p(18,5,hx('819796'))
    # a double string of wooden beads from the brim down one side to the chest
    for i,y in enumerate(range(5,31)):
        c=hx('BE772B') if i%2==0 else hx('884B2B')
        cv.p(14,y,c);cv.p(15,y,hx('884B2B') if i%2==0 else hx('BE772B'));cv.p(13,y,INK) if i%2==0 else None
    # layers of black, red and bone beads round the neck
    for k,(y,cols) in enumerate(((16,('151D28','A53030')),(17,('E7D5B3','151D28')),(18,('A53030','E7D5B3')))):
        for i,x in enumerate(range(17,27)):cv.p(x,y,hx(cols[i%2]))
    # long staff with an axe blade, held in front
    for y in range(4,47):cv.p(11,y,hx('AD7757'));cv.p(12,y,hx('7A4841'));cv.p(10,y,INK) if y%7 else cv.p(10,y,hx('4D2B32'))
    for y in range(-1,12):
        w=int(7-abs(y-5)*1.2)
        for x in range(11-w,11):
            cv.p(x,y,hx('C7CFCC') if x<=11-w+1 else hx('819796'))
        cv.p(11-w-1,y,INK)
    cv.rect(2,2,2,2,INK)
    finish(cv,'2a')
def p3a():
    import random
    rnd=random.Random(6)
    cv=Cv(load_base('kelda'))
    cv.clear(10,0,40,2)
    remap_skin(cv,SK)
    # the hair is dark brown under the crown and down the back
    for y in range(0,25):
        for x in range(10,40):
            q=cv.g(x,y)
            if q[3]>0 and not isskin(q) and q[:3]!=(0,0,0) and q[0]>q[2]+30 and lum(q)<650 and y<22:cv.p(x,y,hx('341C27'))
    # remove the big shield: the body is rebuilt as a dark brown tunic with vertical spotted strips
    cv.clear(10,15,31,38)
    for y in range(16,38):
        x0=19 if y<30 else 19
        for x in range(20,30):
            c=hx('4D2B32')
            if x in (22,25,28):c=hx('7A4841')
            if x in (22,25,28) and (y%4==0):c=hx('E8C170')
            if x==29 or x==20:c=INK
            cv.p(x,y,c)
    for x in range(20,30):cv.p(x,30,hx('341C27'));cv.p(x,31,hx('884B2B') if x%2 else hx('4D2B32'))   # belt
    cv.rect(20,38,29,38,INK);cv.rect(20,36,29,37,hx('4D2B32'))
    # arm (skin) holding the spear at the front, hand low
    for y in range(22,29):cv.p(17,y,hx('7A4841'));cv.p(18,y,hx('4D2B32'));cv.p(16,y,INK)
    cv.p(16,29,hx('7A4841'));cv.p(17,29,hx('7A4841'))
    # a smaller round shield held low and to the side
    for y in range(28,38):
        for x in range(8,19):
            r=math.hypot(x-13.5,y-33)
            if r<=5.2:
                c=hx('884B2B') if (x-13.5)+(y-33)<-1 else (hx('7A4841') if r<4 else hx('4D2B32'))
                if r<1.5:c=hx('BE772B')
                cv.p(x,y,c)
            elif r<=6.2:cv.p(x,y,INK)
    for (x,y) in ((11,31),(15,31),(10,34),(16,34),(13,36)):cv.p(x,y,hx('E8C170'))
    # crown: woven straw, uneven, wider at the top, fibres sticking out, a spotted band, two shells
    rows=[(-5,10),(-4,10),(-3,9),(-2,9),(-1,8),(0,8),(1,7),(2,7),(3,7)]
    for y,hw in rows:
        for x in range(25-hw,25+hw+1):
            c=hx('DE9E41') if (x+y)%3 else hx('BE772B')
            if (x*2+y*3)%7==0:c=hx('E8C170')
            if x==25-hw:c=hx('884B2B')
            cv.p(x,y,c)
        cv.p(25-hw-1,y,INK);cv.p(25+hw+1,y,INK)
    for x in range(10,41):
        pass
    for x in range(25-10,25+11):cv.p(x,-6,INK)
    for x in range(25-7,25+8):
        cv.p(x,4,hx('4D2B32'));cv.p(x,5,hx('341C27'))
        if x%2:cv.p(x,4,hx('E8C170'))
    for x in range(25-10,25+11):                       # loose fibres sticking out at the top
        if rnd.random()<0.8:
            h=rnd.randrange(1,4)
            for k in range(h):
                xx=x+(1 if k>2 and rnd.random()<.5 else 0)
                cv.p(xx,-7-k,hx('DE9E41') if k%2==0 else hx('E8C170'))
    for _ in range(5):                                 # loose fibres at the sides
        y=rnd.randrange(-5,2);cv.p(25-11,y,hx('E8C170'));cv.p(25-12,y-1,hx('DE9E41'))
        cv.p(25+11,y,hx('E8C170'));cv.p(25+12,y-1,hx('DE9E41'))
    for (x,y) in ((19,-1),(29,-2)):cv.p(x,y,CREAM);cv.p(x+1,y,WHITE);cv.p(x,y+1,hx('A8B5B2'))
    # face: lighter rim so it reads, bigger eye, gold dots on cheeks and brow
    for y in range(8,16):
        for x in range(19,28):
            q=cv.g(x,y)
            if isskin(q) and q[:3]==hx('4D2B32')[:3] and cv.g(x-1,y)[3]==0:cv.p(x,y,hx('AD7757'))
    cv.p(22,11,WHITE);cv.p(23,11,hx('090A14'))
    for (x,y) in ((21,9),(23,8),(25,9),(22,13),(24,13),(21,12)):cv.p(x,y,hx('F2C14E'))
    # bamboo collar, yellow-brown, segmented
    for x in range(20,30):
        j=(x%4==0)
        cv.p(x,15,hx('884B2B') if j else hx('DE9E41'));cv.p(x,16,hx('884B2B') if j else hx('BE772B'));cv.p(x,17,hx('4D2B32'))
    # silver bead strap across the chest
    for i in range(14):cv.p(20+i*0.8//1 if False else 20+int(i*0.75),18+i,hx('C7CFCC') if i%2 else hx('A8B5B2')) if 18+i<30 else None
    # spear: long, steel tip, held upright at the front
    for y in range(-4,48):cv.p(14,y,hx('AD7757'));cv.p(15,y,hx('7A4841'))
    for y in range(-9,-2):
        w=max(0,2-abs(y+6)//2)
        for x in range(14-w,16+w):cv.p(x,y,hx('C7CFCC') if x<15 else hx('819796'))
    finish(cv,'3a')
if __name__=='__main__':
    {'1a':p1a,'2a':p2a,'3a':p3a}[sys.argv[1]]()
