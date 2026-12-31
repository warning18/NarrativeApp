from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
src=Image.open('/home/user/NarrativeApp/art/handoff/warriors-stills/goblin8/native64/goblin_olive_64_east.png').convert('RGBA'); sp=src.load()
W=64
out=Image.new('RGBA',(W,W),(0,0,0,0)); op=out.load()
DY=12
for y in range(7,39):
    for x in range(W):
        if sp[x,y][3]: op[x,y+DY]=sp[x,y]
INK=(0,0,0,255)
# legs layer
mat=[[None]*W for _ in range(W)]
def poly(m,pts):
    mk=Image.new('L',(W,W),0); ImageDraw.Draw(mk).polygon(pts,fill=255); a=mk.load()
    for y in range(W):
        for x in range(W):
            if a[x,y]: mat[y][x]=m
poly('pants',[(24,50),(40,49),(46,49),(48,52),(47,54),(26,54),(23,52)])      # crossed thighs
poly('pants',[(30,52),(45,52),(47,54),(30,54)])                                 # shin
poly('pants',[(34,51),(37,46),(43,44),(47,46),(47,52),(40,53)])   # raised knee
poly('boot',[(43,51),(50,52),(51,54),(44,54)])
RAMP={'pants':[(64,55,45),(94,80,65),(115,96,74)],'boot':[(26,25,20),(38,37,29),(51,55,39)]}
def m(x,y): return mat[y][x] if 0<=x<W and 0<=y<W else None
lay=Image.new('RGBA',(W,W),(0,0,0,0)); lp=lay.load()
for y in range(W):
    for x in range(W):
        k=mat[y][x]
        if not k: continue
        sh,mid,li=RAMP[k]; c=mid
        if m(x,y-1)!=k or m(x-1,y)!=k: c=li
        if m(x,y+1)!=k or m(x+1,y)!=k: c=sh
        lp[x,y]=c+(255,)
# stitches / folds
for x in range(30,44,3): lp[x,52]=(64,55,45,255) if lp[x,52][3] else lp[x,52]
# composite: legs behind the torso's bottom row but in front of the arm? legs first, then body
res=Image.new('RGBA',(W,W),(0,0,0,0)); res.alpha_composite(lay); res.alpha_composite(out)
# outline legs
rp=res.load()
for y in range(W):
    for x in range(W):
        if rp[x,y][3]==0:
            for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                xx,yy=x+dx,y+dy
                if 0<=xx<W and 0<=yy<W and lp[xx,yy][3]: rp[x,y]=INK;break
sh=Image.new('RGBA',(W,W),(0,0,0,0)); sh.paste(res,(0,-2)); res=sh
res.save('/tmp/g8/goblin_sit_east.png');print(res.getbbox())
b=Image.new('RGBA',(W,W),(48,46,60,255));b.alpha_composite(res);b.resize((W*8,W*8),Image.NEAREST).save('/tmp/g8/sit.png')
