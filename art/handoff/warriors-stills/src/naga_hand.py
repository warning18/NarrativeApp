from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
im=Image.open('/home/user/NarrativeApp/art/handoff/warriors-stills/naga_a_still.png').convert('RGBA'); px=im.load()
W,Hh=im.size
def P(x,y,c):
    if 0<=x<W and 0<=y<Hh: px[x,y]=(H(c) if isinstance(c,str) else c)+(255,)
INK='090A14'
# eyes: pale gold, half closed
for y in range(10,15):
    for x in range(W):
        r,g,b,a=px[x,y]
        if (r,g,b)==(165,48,48) or (r,g,b)==H('A53030'): P(x,y,'E8C170')
        if (r,g,b)==H('EBEDE9') and y<=13 and (x<14 or x>20): P(x,y,'E8C170')
# calmer mouth: thin straight line
for x in range(14,21): P(x,18,'394A50')
P(13,17,'577277');P(21,17,'577277')
# mantle: scale cape over both shoulders/upper arms, left x3..10 ; mirror x -> 33-x
def mantle_side(left):
    cols=range(4,10)
    for y in range(20,32):
        bot = 34 - (1 if y>=33 else 0)
        for x in cols:
            xx=x if left else 33-x
            # silhouette: shoulder rounding at top, scalloped bottom
            top=20+ (3 if x<=4 else 2 if x<=5 else 1 if x<=6 else 0)
            if y<top: continue
            if y>=30 and (x+y)%2: continue
            if y>=31 and x%2==0: continue
            # scale pattern
            row=(y-20)//2
            lit = (y==top or x==4)
            if (y-20)%2==1 and (x+row)%2==0: c='394A50'
            elif lit: c='819796'
            else: c='577277'
            P(xx,y,c)
    # outline around mantle
    for y in range(19,36):
        for x in range(2,12):
            xx=x if left else 33-x
            if 0<=xx<W and px[xx,y][3]==0:
                for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                    a,b=xx+dx,y+dy
                    if 0<=a<W and 0<=b<Hh and px[a,b][3] and px[a,b][:3]!=H(INK) and 3<= (a if left else 33-a) <=10 and 20<=b<=32 and px[a,b][:3] in [H('819796'),H('577277'),H('394A50')]:
                        P(xx,y,INK);break
mantle_side(True);mantle_side(False)
# barbels
def barb(pts,c1='A8B5B2',c2='C7CFCC'):
    for i,(x,y) in enumerate(pts): P(x,y,c2 if i%3==0 else c1)
b1=[(15,19),(15,20),(14,21),(14,22),(14,23),(15,24),(15,25),(14,26),(14,27),(14,28)]
b2=[(17,19),(17,20),(17,21),(17,22),(16,23),(16,24),(17,25),(17,26),(16,27),(16,28),(16,29),(17,30),(17,31),(17,32)]
b3=[(19,19),(19,20),(20,21),(20,22),(20,23),(19,24),(19,25),(20,26),(20,27),(20,28),(19,29)]
for b in (b1,b2,b3): barb(b)
im.save('/tmp/tr/naga_edit.png')
# shorten: drop 6 rows from lower body
def drop(im,rows):
    keep=[y for y in range(im.height) if y not in rows]
    o=Image.new('RGBA',(im.width,len(keep)))
    for j,y in enumerate(keep): o.paste(im.crop((0,y,im.width,y+1)),(0,j))
    return o
out=drop(im,set(range(36,42)))
out.save('/tmp/tr/naga_short.png'); print(out.size)
s=Image.new('RGBA',(3*330,560),(48,46,60,255))
s.alpha_composite(Image.open('/home/user/NarrativeApp/art/handoff/warriors-stills/naga_a_still.png').convert('RGBA').resize((34*9,56*9),Image.NEAREST),(0,0))
s.alpha_composite(im.resize((34*9,56*9),Image.NEAREST),(330,0))
s.alpha_composite(out.resize((34*9,out.height*9),Image.NEAREST),(660,0))
s.convert('RGB').save('/tmp/tr/nc.png')
