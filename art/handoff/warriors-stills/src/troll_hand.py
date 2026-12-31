import sys
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
W,Hh=36,56
VAR=sys.argv[1] if len(sys.argv)>1 else 'A'
INK=H('090A14')
RAMP={'skin':{'A':[H('19332D'),H('25562E'),H('468232')],'B':[H('2a4140' if False else '394A50'),H('577277'),H('819796')],'C':[H('19332D'),H('25562E'),H('577277')]}[VAR],
 'hair':[H('090A14'),H('151D28'),H('394A50')],
 'cloth':[H('4D2B32'),H('7A4841'),H('AD7757')],
 'belt':[H('241527'),H('341C27'),H('602C2C')],
 'pants':[H('151D28'),H('202E37'),H('394A50')],
 'boot':[H('090A14'),H('151D28'),H('202E37')],
 'ear':[H('19332D'),H('25562E'),H('577277' if VAR=='C' else '468232')]}
mat=[[None]*W for _ in range(Hh)]
det={}
def fill(m,x1,x2,y):
    for x in range(x1,x2+1):
        if 0<=x<W: mat[y][x]=m
def sym(m,x1,x2,y):  # x1..x2 on left, mirrored (axis between 17 and 18)
    fill(m,x1,x2,y); fill(m,35-x2,35-x1,y)
# hair
for y,hw in zip(range(1,8),[5,7,8,8,8,8,8]): fill('hair',18-hw,17+hw,y)
# ears (long, pointed, up-out)
ear={12:(7,9),11:(5,9),10:(4,9),9:(3,8),8:(3,6),7:(2,4),6:(2,3)}
for y,(a,b) in ear.items(): sym('ear',a,b,y)
# face
face={7:6,8:7,9:7,10:7,11:7,12:7,13:7,14:7,15:6,16:6,17:6,18:6,19:5,20:4,21:3}
for y,hw in face.items(): fill('skin',18-hw,17+hw,y)
# neck
for y in (22,23): fill('skin',14,21,y)
# torso skin chest (v) y24-28
for y in range(24,29): fill('skin',12,23,y)
# tunic
for y in range(24,44): fill('cloth',10,25,y)
# chest opening (scoop)
for y,hw in zip(range(24,30),[5,5,4,3,2,1]): fill('skin',18-hw,17+hw,y)
# arms
sym('skin',6,9,24)
for y in (25,26,27): sym('skin',5,9,y)
for y in range(28,32): sym('skin',3,9,y)
for y in range(32,34): sym('skin',4,9,y)
for y in range(34,40): sym('skin',3,8,y)
sym('skin',3,7,40)
for y in range(41,46): sym('skin',2,8,y)
sym('skin',3,7,46)
# belt
for y in (37,38): fill('belt',10,25,y)
# pants & boots
for y in range(44,52): sym('pants',11,16,y)
for y in range(52,55): sym('boot',10,16,y)
# arm sleeve-edge: tunic over shoulders
for y in (24,25): sym('cloth',8,12,y)
# --- render with auto shading
img=Image.new('RGBA',(W,Hh),(0,0,0,0)); px=img.load()
def m(x,y): return mat[y][x] if 0<=x<W and 0<=y<Hh else None
for y in range(Hh):
    for x in range(W):
        k=mat[y][x]
        if not k: continue
        sh,mid,li=RAMP[k]
        c=mid
        if m(x-1,y)!=k or m(x,y-1)!=k: c=li
        if m(x+1,y)!=k or m(x,y+1)!=k: c=sh
        if k=='hair': c=mid
        px[x,y]=c+(255,)
def P(x,y,c): px[x,y]=(H(c) if isinstance(c,str) else c)+(255,)
for x in range(W):  pass
# hair texture: pulled-back lines
for y in range(1,7):
    for x in range(12,24):
        if px[x,y][3] and (x+y//2)%3==0: px[x,y]=RAMP['hair'][2]+(255,)
# brow, eyes
for x in range(11,17): P(x,10,'151D28')
for x in range(19,25): P(x,10,'151D28')
P(10,10,'151D28');P(25,10,'151D28')
for x in (11,12,13,14,15): P(x,11,'394A50' if VAR!='A' else '19332D')
for x in (20,21,22,23,24): P(x,11,'394A50' if VAR!='A' else '19332D')
for x in range(12,16): P(x,12,'151D28')   # heavy lid
for x in range(20,24): P(x,12,'151D28')
P(13,13,'E8C170');P(14,13,'E8C170');P(21,13,'E8C170');P(22,13,'E8C170')
# nose
for y in (11,12,13,14): P(17,y,RAMP['skin'][2]); P(18,y,RAMP['skin'][1])
P(16,15,RAMP['skin'][0]);P(19,15,RAMP['skin'][0]);P(17,16,RAMP['skin'][0]);P(18,16,RAMP['skin'][0])
P(16,16,'151D28');P(19,16,'151D28')
# mouth calm + tusks
for x in range(14,22): P(x,18,'151D28')
P(13,17,'E7D5B3');P(13,18,'E7D5B3');P(22,17,'E7D5B3');P(22,18,'E7D5B3')
for x in (15,16,17,18,19,20): P(x,19,RAMP['skin'][0])
# cheek tattoo (pale) left cheek
for (x,y) in [(10,13),(11,13),(11,14),(11,15),(10,15),(12,16),(11,16)]: P(x,y,'C7CFCC')
# chest chevrons
for (x,y) in [(15,25),(16,26),(17,27),(18,27),(19,26),(20,25),(14,24),(21,24)]:
    if px[x,y][3]: P(x,y,'C7CFCC')
# arm tattoos: bands
def band(y,x1,x2,dot=False):
    for x in range(x1,x2+1):
        if dot and (x-x1)%2: continue
        if px[x,y][3]: P(x,y,'C7CFCC')
for (a,b) in ((5,9),(26,30)):
    band(27,a,b); band(29,a,b,True)
for (a,b) in ((3,8),(27,32)):
    band(35,a,b); 
    for i,x in enumerate(range(a,b+1)):
        if px[x,37][3]: P(x,37,'C7CFCC') if i%2==0 else None
        if px[x,38][3]: P(x,38,'C7CFCC') if i%2==1 else None
# belt buckle
P(17,37,'D7B594');P(18,37,'D7B594');P(17,38,'AD7757');P(18,38,'AD7757')
# tunic: hem stitches and neck trim
for x in range(11,25,2): P(x,43,'4D2B32')
for x in range(10,26):
    if px[x,43][3]: P(x,43,'4D2B32') if x%2 else None
# hands: knuckle shade
for (a,b) in ((2,8),(27,33)):
    for x in range(a,b+1):
        if px[x,43][3] and (x-a)%2==0: P(x,43,RAMP['skin'][0])
# outline
out=img.copy(); op=out.load()
for y in range(Hh):
    for x in range(W):
        if px[x,y][3]==0:
            for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
                xx,yy=x+dx,y+dy
                if 0<=xx<W and 0<=yy<Hh and px[xx,yy][3]: op[x,y]=INK+(255,); break
out.save(f'/tmp/tr/troll_{VAR}.png'); print(out.getbbox())
