from PIL import Image,ImageDraw,ImageFont
import numpy as np, random
from collections import Counter
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
src=Image.open(R+'naga_dragon/finished_12.png').convert('RGBA'); a=np.array(src); H,W=a.shape[:2]
def col(x,y): return tuple(int(v) for v in a[y,x,:3]) if a[y,x,3] else None
def put(x,y,c): 
    if 0<=x<W and 0<=y<H: a[y,x]=(*c,255)
INKC=(5,2,1)
def reduce(patch,s):
    h,w=patch.shape[:2]; th=max(1,round(h*s)); tw=max(1,round(w*s)); out=np.zeros((th,tw,4),np.uint8)
    for j in range(th):
        for i in range(tw):
            y0,y1=j*h/th,(j+1)*h/th; x0,x1=i*w/tw,(i+1)*w/tw; c=Counter()
            for y in range(int(y0),min(h,int(np.ceil(y1)))):
                for x in range(int(x0),min(w,int(np.ceil(x1)))):
                    p=tuple(int(v) for v in patch[y,x]); c[p]+=(1 if p[3] else 0.6)
            out[j,i]=c.most_common(1)[0][0]
    return out
def isbeige(c): r,g,b=c; return r>=125 and g>=105 and b<=135 and r-b>=40 and r>=g>=b
def isfin(c): r,g,b=c; return r>=150 and g<=125 and b<=100 and r-g>=45
# ---- 1) antlers: ~55 %, single fork
def shrink(maskf,s,rooter,box):
    global a
    x0b,x1b,y0b,y1b=box
    m=np.zeros((H,W),bool)
    for y in range(y0b,y1b):
        for x in range(x0b,x1b):
            if a[y,x,3] and maskf(col(x,y)): m[y,x]=True
    if not m.any(): return None
    ys,xs=np.where(m); y0,y1,x0,x1=ys.min(),ys.max(),xs.min(),xs.max()
    old=m.copy()
    for y in range(max(0,y0-1),min(H,y1+2)):
        for x in range(max(0,x0-1),min(W,x1+2)):
            if a[y,x,3] and not m[y,x] and sum(col(x,y))<110 and any(0<=x+dx<W and 0<=y+dy<H and m[y+dy,x+dx] for dx in(-1,0,1) for dy in(-1,0,1)): old[y,x]=True
    patch=a[y0:y1+1,x0:x1+1].copy(); patch[~m[y0:y1+1,x0:x1+1]]=0
    a[old]=0
    sm=reduce(patch,s); th,tw=sm.shape[:2]
    rx,ry=rooter(x0,x1,y0,y1)
    nx=rx-(tw//2) if rooter.__name__=='rc' else (rx-tw+1 if rooter.__name__=='rl' else rx); ny=ry-th+1
    for j in range(th):
        for i in range(tw):
            if sm[j,i,3] and 0<=ny+j<H and 0<=nx+i<W: a[ny+j,nx+i]=sm[j,i]
    return (nx,ny,tw,th)
def rl(x0,x1,y0,y1): return (x1,y1)
def rr(x0,x1,y0,y1): return (x0,y1)
def rc(x0,x1,y0,y1): return ((x0+x1)//2,y1)
# the old antlers are two big branching shapes either side of the crest
left=shrink(isbeige,0.55,rl,(10,31,0,16)); right=shrink(isbeige,0.55,rr,(33,56,0,16))
print('antlers',left,right)
BEIGE=(206,191,150);BEIGE2=(166,147,103)
for (x,y,tw,th),sg in ((left,-1),(right,1)):
    mx=x+tw//2; my=y+th//2
    put(mx+sg*1,my-1,BEIGE); put(mx+sg*2,my-2,BEIGE2)      # the single fork
# ---- 2) crest: smaller
cr=shrink(isfin,0.7,rc,(29,37,0,14)); print('crest',cr)
# ---- 3) whiskers and beard off the chest, two short barbels
chest=[(100,108,81),(97,100,73),(113,122,92),(90,84,60)]
for y in range(21,42):
    for x in range(26,42):
        c=col(x,y)
        if c and (c in [(95,139,125),(120,155,139),(113,146,128),(73,118,108),(74,100,85)]) :
            a[y,x,:3]=chest[(x+y)%3]
for (bx,by) in ((31,22),(36,22)):
    for k in range(4): put(bx,by+k,(150,196,176) if k%2==0 else (113,146,128))
# ---- 4) eyes: larger, open, bright amber
amb=[(x,y) for y in range(13,24) for x in range(22,52) if col(x,y) and col(x,y)[0]>=200 and 140<col(x,y)[1]<200 and col(x,y)[2]<110]
print('eye px',amb)
for (x,y) in amb:
    for dx,dy in((0,0),(1,0),(0,1),(1,1)): put(x+dx,y+dy,(244,184,58))
    put(x,y,(255,230,130))
# stray single pixels in the head area
for y in range(0,20):
    for x in range(W):
        if a[y,x,3] and not any(0<=x+dx<W and 0<=y+dy<H and a[y+dy,x+dx,3] for dx in(-1,0,1) for dy in(-1,0,1) if (dx,dy)!=(0,0)): a[y,x]=0
for (ex,ey) in ((28,18),(36,18)):
    for dx,dy in((0,0),(1,0),(0,1),(1,1)): put(ex+dx,ey+dy,(244,184,58))
    put(ex,ey,(255,230,130))
# ---- 5) brighter, clearer teal
for y in range(H):
    for x in range(W):
        c=col(x,y)
        if c and c[1]>c[0]+22 and c[2]>c[0]+12 and sum(c)>60:
            r,g,b=c; a[y,x,:3]=(int(r*0.9),min(255,int(g*1.12+12)),min(255,int(b*1.12+8)))
# ---- 6) slimmer shoulders and arms: remove columns and pull the outer parts inward
def squeeze(a,rows,left_cols,right_cols):
    for y in rows:
        row=a[y].copy(); new=np.zeros_like(row)
        # left part moves right by len(left_cols), right part moves left by len(right_cols)
        keep=[x for x in range(W) if x not in left_cols and x not in right_cols]
        lx=min(left_cols); rx=max(right_cols)
        for x in range(W):
            if x in left_cols or x in right_cols: continue
            nx=x+(len(left_cols) if x<lx else 0)-(len(right_cols) if x>rx else 0)
            if 0<=nx<W and row[x,3]: new[nx]=row[x]
        a[y]=new
    return a
a=squeeze(a,range(21,36),[17,18],[51,52]); a=squeeze(a,range(36,50),[16],[54])
from scipy import ndimage
lab,k=ndimage.label(a[...,3]>0,structure=np.ones((3,3)))
if k>1:
    sizes=ndimage.sum(a[...,3]>0,lab,range(1,k+1)); big=1+int(np.argmax(sizes))
    for j in range(1,k+1):
        if j!=big and sizes[j-1]<=12: a[lab==j]=0
im=Image.fromarray(a); im.save(R+'naga_dragon/younger_draft_12.png')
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
items=[('human 43',L('human_warrior_still.png')),('goblin (game 38)',L('goblin8/native64/goblin_olive_64_south.png')),('troll C',L('troll_lean/finished_C_4.png')),('C horns 60%',L('troll_lean/finished_C_4_horns60.png')),('C horns 45%',L('troll_lean/finished_C_4_horns45.png')),('Naga #12',L('naga_dragon/finished_12.png')),('Naga younger draft',fig(im))]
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
sheet((24,22,32,255),R+'troll_lean/lineup_horns_and_young_naga_dark.png'); sheet(stone,R+'troll_lean/lineup_horns_and_young_naga_stone.png')
