from PIL import Image,ImageDraw
src=Image.open('/home/user/NarrativeApp/art/handoff/warriors-stills/goblin8/native64/goblin_olive_64_east.png').convert('RGBA'); sp=src.load()
W=64
body=Image.new('RGBA',(W,W),(0,0,0,0)); bp=body.load()
DY=10
for y in range(7,39):
    for x in range(W):
        if sp[x,y][3]:
            # drop the lower arm (left lobe) below the elbow; it is redrawn
            bp[x,y+DY]=sp[x,y]
INK=(0,0,0,255)
mat=[[None]*W for _ in range(W)]
def poly(m,pts):
    mk=Image.new('L',(W,W),0); ImageDraw.Draw(mk).polygon(pts,fill=255); a=mk.load()
    for y in range(W):
        for x in range(W):
            if a[x,y]: mat[y][x]=m
poly('pants',[(27,48),(32,47),(40,43),(46,45),(45,49),(38,51),(30,53),(26,53)])   # thigh up to the knee
poly('pants',[(40,44),(46,45),(48,52),(42,52)])                                     # shin down to the foot
poly('boot',[(42,51),(52,52),(53,54),(42,54)])                                      # boot flat
poly('skin',[(37,41),(42,41),(43,44),(38,45)])                                      # hand on the knee
RAMP={'pants':[(64,55,45),(94,80,65),(115,96,74)],'boot':[(26,25,20),(38,37,29),(60,62,48)],'skin':[(66,72,54),(105,127,84),(122,140,102)]}
def m(x,y): return mat[y][x] if 0<=x<W and 0<=y<W else None
def render(keys):
    lay=Image.new('RGBA',(W,W),(0,0,0,0)); lp=lay.load()
    for y in range(W):
        for x in range(W):
            k=mat[y][x]
            if k not in keys: continue
            sh,mid,li=RAMP[k]; c=mid
            if m(x,y-1)!=k or m(x-1,y)!=k: c=li
            if m(x,y+1)!=k or m(x+1,y)!=k: c=sh
            lp[x,y]=c+(255,)
    return lay
legs=render(('pants','boot')); arm=render(('skin',))
lgp=legs.load()
for x in range(31,44,3):
    if lgp[x,47][3]: lgp[x,47]=(64,55,45,255)
for x in (44,46): 
    if lgp[x,48][3]: lgp[x,48]=(64,55,45,255)
def outline(img,ref):
    p=img.load(); r=ref.load()
    for y in range(W):
        for x in range(W):
            if p[x,y][3]==0:
                for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                    xx,yy=x+dx,y+dy
                    if 0<=xx<W and 0<=yy<W and r[xx,yy][3]: p[x,y]=INK;break
res=Image.new('RGBA',(W,W),(0,0,0,0)); res.alpha_composite(legs); outline(res,legs)
res.alpha_composite(body)
a2=Image.new('RGBA',(W,W),(0,0,0,0)); a2.alpha_composite(arm); outline(a2,arm); res.alpha_composite(a2)
# fingers on the hand
rp=res.load()
for (x,y) in [(41,43),(43,43)]: rp[x,y]=(66,72,54,255)
sh=Image.new('RGBA',(W,W),(0,0,0,0)); sh.paste(res,(0,0)); res=sh
res.save('/tmp/g8/goblin_sit2.png'); print(res.getbbox())
b=Image.new('RGBA',(W,W),(48,46,60,255));b.alpha_composite(res);b.resize((W*8,W*8),Image.NEAREST).save('/tmp/g8/sit2.png')
