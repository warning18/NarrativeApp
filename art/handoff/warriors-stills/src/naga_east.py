from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
W,Hh=46,56
INK=H('090A14')
RAMP={'scale':[H('394A50'),H('577277'),H('819796')],'brown':[H('4D2B32'),H('7A4841'),H('AD7757')],'belly':[H('7A4841'),H('AD7757'),H('C09473')],'mantle':[H('394A50'),H('577277'),H('819796')],'dark':[H('151D28'),H('202E37'),H('394A50')]}
mat=[[None]*W for _ in range(Hh)]
def poly(m,pts):
    mk=Image.new('L',(W,Hh),0); ImageDraw.Draw(mk).polygon(pts,fill=255)
    a=mk.load()
    for y in range(Hh):
        for x in range(W):
            if a[x,y]: mat[y][x]=m
# ---- back to front
poly('scale',[(7,44),(1,46),(0,50),(3,53),(10,52)])            # tail tip behind
poly('scale',[(9,37),(21,37),(24,42),(27,48),(27,54),(14,55),(8,54),(6,49),(7,43)])   # coil
poly('scale',[(17,46),(28,46),(31,50),(28,55),(18,55)])         # front coil
poly('belly',[(19,38),(23,38),(26,43),(28,49),(25,50),(22,44)]) # belly strip
poly('belly',[(22,48),(28,48),(29,52),(26,54),(23,52)])
poly('brown',[(9,21),(20,21),(22,26),(21,37),(9,37),(8,28)])    # torso
poly('scale',[(12,15),(19,15),(20,22),(11,22)])                 # neck
poly('scale',[(7,6),(10,2),(15,0),(20,1),(22,5),(22,9),(29,12),(29,15),(25,17),(18,18),(11,17),(8,13),(7,9)])  # head
poly('scale',[(10,4),(6,1),(7,0),(14,3)])                       # crest
poly('mantle',[(7,21),(18,21),(19,28),(17,33),(10,34),(7,30)])  # mantle
poly('scale',[(16,32),(20,32),(21,42),(16,42)])                 # arm
# ---- render with auto shading
img=Image.new('RGBA',(W,Hh),(0,0,0,0)); px=img.load()
def m(x,y): return mat[y][x] if 0<=x<W and 0<=y<Hh else None
for y in range(Hh):
    for x in range(W):
        k=mat[y][x]
        if not k: continue
        sh,mid,li=RAMP[k]; c=mid
        if m(x-1,y)!=k or m(x,y-1)!=k: c=li
        if m(x+1,y)!=k or m(x,y+1)!=k: c=sh
        px[x,y]=c+(255,)
def P(x,y,c):
    if 0<=x<W and 0<=y<Hh: px[x,y]=(H(c) if isinstance(c,str) else c)+(255,)
# scale texture on tail, neck, head
for y in range(Hh):
    for x in range(W):
        if mat[y][x] in('scale','mantle') and px[x,y][:3]==H('577277'):
            if y%3==1 and (x+y//3)%3==0: P(x,y,'394A50')
# mantle hem scallops + lit
for y in range(21,35):
    for x in range(6,20):
        if mat[y][x]=='mantle' and y>=33 and x%2==0: px[x,y]=(0,0,0,0); mat[y][x]=None
# head details
for x in range(18,22): P(x,9,'151D28')           # heavy brow / lid
for x in (19,20): P(x,10,'E8C170')               # half-closed pale gold eye
P(18,10,'202E37');P(21,10,'202E37')
for x in range(22,29): P(x,13,'202E37') if px[x,13][3] else None
for x in range(21,28): P(x,14,'394A50')           # calm mouth
P(28,12,'151D28')                                 # nostril
for x in range(11,17): P(x,3,'819796')           # crest highlight
# barbels
for pts in ([(24,17),(24,18),(24,19),(25,20),(25,21),(25,22),(24,23),(24,24),(24,25),(24,26)],
            [(22,17),(22,18),(22,19),(22,20),(21,21),(21,22),(21,23),(22,24),(22,25),(22,26),(22,27),(22,28),(21,29),(21,30),(21,31)]):
    for i,(x,y) in enumerate(pts): P(x,y,'C7CFCC' if i%3==0 else 'A8B5B2')
# breastplate details: back strap, chest edge
for y in range(22,37): P(9,y,'341C27')
for x in range(10,21): P(x,28,'4D2B32')
# hand
for x in range(16,21): P(x,41,'819796')
# bracer on the arm
for x in range(15,20): P(x,35,'7A4841'); P(x,36,'4D2B32')
# outline
out=img.copy(); op=out.load()
for y in range(Hh):
    for x in range(W):
        if px[x,y][3]==0:
            for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                xx,yy=x+dx,y+dy
                if 0<=xx<W and 0<=yy<Hh and px[xx,yy][3]: op[x,y]=INK+(255,);break
out.save('/tmp/tr/naga_east.png');print(out.getbbox())
b=Image.new('RGBA',(W,Hh),(48,46,60,255));b.alpha_composite(out)
b.resize((W*10,Hh*10),Image.NEAREST).save('/tmp/tr/ne.png')
