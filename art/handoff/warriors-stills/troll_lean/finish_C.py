from PIL import Image,ImageDraw,ImageFont
import random
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
im=Image.open(R+'troll_lean/cand_04.png').convert('RGBA'); px=im.load()
def P(x,y,c): px[x,y]=tuple(c)+(255,)
INK=(1,2,6)
# 1) horn clean-up: grey-brown half pixels -> ivory shades (horn zones only)
MAP={(91,83,66):(186,168,136),(101,95,78):(200,186,156),(66,59,42):(140,124,98),(73,67,52):(150,134,106),(84,66,52):(150,134,106),(59,47,37):(120,106,84)}
for y in range(2,18):
    for x in range(64):
        if 25<=x<=38 and y>=6: continue
        c=px[x,y][:3]
        if px[x,y][3] and c in MAP: P(x,y,MAP[c])
# 2) skin: one step lighter and more saturated blue
for y in range(14,64):
    for x in range(64):
        r,g,b,a=px[x,y]
        if a and b>r+14 and b>=g and r+g+b>110:
            nr=int(r*0.92); ng=int(g*1.03+3); nb=min(255,int(b*1.12+6))
            px[x,y]=(nr,ng,nb,255)
# 3) eyes: pale gold
for y in range(19,23):
    for x in range(26,40):
        r,g,b,a=px[x,y]
        if a and min(r,g,b)>=200: px[x,y]=(226,200,140,255)
# 4) ears slightly longer (left, mirrored x -> 63-x)
SK=(70,112,160);SKL=(96,140,188);SKD=(50,84,124)
for (x,y,c) in [(21,16,SK),(20,15,SK),(20,14,SKL),(19,13,SKL)]:
    for X in (x,63-x): P(X,y,c)
for (x,y) in [(18,13),(19,12),(20,13),(19,14),(21,14),(21,15),(22,16),(21,17)]:
    for X in (x,63-x):
        if not px[X,y][3]: P(X,y,INK)
# 5) dreadlocks thicker and longer on the shoulders
H1,H2,H3=(38,39,40),(54,55,56),(25,27,29)
for X0 in (25,40):
    for y in range(22,38):
        k=(y*7+X0)%5
        P(X0,y,H2 if k==0 else H1)
for X0 in (26,27,38,39):
    for y in range(33,39):
        P(X0,y,H3 if (y+X0)%3 else H1)
for X0 in (24,41):
    for y in range(25,35): 
        if not px[X0,y][3] or px[X0,y][:3] in ((1,2,6),): P(X0,y,H3)
# 6) tusks: short, 3 px
for X in (29,35):
    for y,c in ((26,(226,212,178)),(27,(226,212,178)),(28,(246,238,214))): P(X,y,c)
# 7) light edge: continuous short segments, upper shoulders and forearms
LE=(130,170,206)
SKIN=lambda c: c[2]>c[0]+14 and c[2]>=c[1] and sum(c)>110
for y in list(range(24,35))+list(range(38,51)):
    xs=[x for x in range(64) if px[x,y][3] and SKIN(px[x,y][:3])]
    if not xs: continue
    if (y%5)<3:
        for x in (min(xs),max(xs)): P(x,y,LE)
im.save(R+'troll_lean/finished_C_4.png')
# sheet
def fig(i): return i.crop(i.getbbox())
def stone():
    s=Image.new('RGBA',(64,64),(28,38,66,255)); d=ImageDraw.Draw(s); random.seed(3)
    for y in range(0,64,8):
        d.line([(0,y),(63,y)],fill=(20,28,52,255)); off=(y//8%2)*8
        for x in range(off,64,16): d.line([(x,y),(x,y+7)],fill=(20,28,52,255))
    for _ in range(120): s.putpixel((random.randrange(64),random.randrange(64)),(34,46,78,255))
    return s
def L(p): return fig(Image.open(R+p).convert('RGBA'))
items=[('human 43',L('human_warrior_still.png')),('goblin (game 38)',L('goblin8/native64/goblin_olive_64_south.png')),('A (#1, horns)',L('troll_lean/finished_A_1.png')),('A + tusks',L('troll_lean/finished_A_1_tusks.png')),('C (#4, tied dreads)',fig(im)),('B (#8)',L('troll_lean/finished_B_8.png'))]
for n,f in items: print(n,f.size)
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',11)
S=3;CW=64;BASE=63;Wd=CW*S+24
def sheet(bg,out):
    sh=Image.new('RGB',(Wd*len(items),CW*S+22+CW+40),(24,22,32));d=ImageDraw.Draw(sh)
    for i,(n,f) in enumerate(items):
        c=bg() if callable(bg) else Image.new('RGBA',(CW,CW),bg)
        c.alpha_composite(f,((CW-f.width)//2,BASE+1-f.height)); x=i*Wd
        sh.paste(c.convert('RGB').resize((CW*S,CW*S),Image.NEAREST),(x+8,22)); sh.paste(c.convert('RGB'),(x+8,CW*S+30))
        d.text((x+8,4),f'{n} {f.size[0]}x{f.size[1]}',font=F,fill=(242,193,78))
    sh.save(out)
sheet((24,22,32,255),R+'troll_lean/lineup_C_dark.png'); sheet(stone,R+'troll_lean/lineup_C_night_stone.png')
