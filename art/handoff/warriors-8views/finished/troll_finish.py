from PIL import Image
import numpy as np
D='/home/user/NarrativeApp/art/handoff/warriors-8views/troll/'
OUT='/tmp/t2/troll8/'
import os; os.makedirs(OUT,exist_ok=True)
dirs=['south','south-east','east','north-east','north','north-west','west','south-west']
INK=(18,17,15)
HAIR1,HAIR2=(28,24,30),(38,35,50)
NEW1,NEW2,NEW3,NEW4=(42,42,60),(62,66,92),(30,30,46),(88,94,124)   # dark slate blue, lighter strands
SK=(106,117,101);SKS=(66,75,62)
for n in dirs:
    im=Image.open(D+f'troll_{n}.png').convert('RGBA'); a=np.array(im); H,W=a.shape[:2]
    def col(x,y): return tuple(int(v) for v in a[y,x,:3]) if 0<=x<W and 0<=y<H and a[y,x,3] else None
    # hair recolour: interior hair pixels (hair colours or ink) not touching skin, cloth or the outside
    hc=(HAIR1,HAIR2,INK)
    def cand(x,y):
        if col(x,y) not in hc: return False
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
            c=col(x+dx,y+dy)
            if c is None or c not in hc: return False
        return True
    hairmask=np.zeros((H,W),bool)
    seeds=[(x,y) for y in range(H) for x in range(W) if cand(x,y)]
    seeds.sort(key=lambda p:(p[1],p[0]))
    from collections import deque
    seen=set(); q=deque([seeds[0]]) if seeds else deque()
    while q:
        x,y=q.popleft()
        if (x,y) in seen or not cand(x,y): continue
        seen.add((x,y)); hairmask[y,x]=True
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,-1),(1,-1),(-1,1)): q.append((x+dx,y+dy))
    if n in ('south-east','south-west'):
        for y in range(18,41):
            for x in range(W):
                inx=(x<=26) if n=='south-east' else (x>=37)
                if inx and col(x,y) in hc and not hairmask[y,x]:
                    nb=[col(x+dx,y+dy) for dx,dy in((1,0),(-1,0),(0,1),(0,-1))]
                    if all((c is not None and c in hc) for c in nb):
                        hairmask[y,x]=True
    # also the knot and any hair colour pixel touching the component
    for y in range(H):
        for x in range(W):
            if col(x,y) in (HAIR1,HAIR2) and not hairmask[y,x] and all(col(x+dx,y+dy) is not None for dx,dy in((1,0),(-1,0),(0,1),(0,-1))):
                if any(0<=x+dx<W and 0<=y+dy<H and hairmask[y+dy,x+dx] for dx in(-1,0,1) for dy in(-1,0,1)): hairmask[y,x]=True
    for y in range(H):
        for x in range(W):
            if hairmask[y,x]:
                c=col(x,y)
                strand = (x%3==1) and (((y+(x*7)%6)%7)<3)
                if c==HAIR2: a[y,x,:3]=NEW2
                elif c==INK: a[y,x,:3]=NEW4 if strand else NEW1
                else: a[y,x,:3]=NEW4 if strand else NEW1
    # facial finishing (needs the eye)
    eyes=[(x,y) for y in range(H) for x in range(W) if col(x,y)==(194,152,67)]
    skin=lambda c: c in (SK,SKS,(79,87,74),(92,101,87),(57,62,52))
    if n in ('south','south-east','east','south-west','west') and eyes:
        for (ex,ey) in eyes:
            for x in range(ex-2,ex+3):
                for y in (ey-2,ey-1):
                    if 0<=x<W and skin(col(x,y)): a[y,x,:3]=INK       # heavier brow
    # tusks: lengthen/duplicate cream pixels
    cream=[(x,y) for y in range(H) for x in range(W) if col(x,y)==(231,213,179)]
    for (x,y) in cream:
        if y>0 and skin(col(x,y-1)): a[y-1,x,:3]=(231,213,179)
    # side-view nose: extend the tip
    if n in ('east','west') and eyes:
        ex,ey=eyes[0]
        ty=ey+3
        xs=[x for x in range(W) if skin(col(x,ty))]
        if xs:
            tip=max(xs) if n=='east' else min(xs)
            d=1 if n=='east' else -1
            for (yy,c) in ((ty,SK),(ty-1,SK),(ty+1,SKS)):
                x1=tip+d
                if 0<=x1<W and a[yy,x1,3]==0: a[yy,x1]=(*c,255)
            for yy in (ty-1,ty,ty+1):
                x2=tip+2*d
                if 0<=x2<W and a[yy,x2,3]==0: a[yy,x2]=(*INK,255)
    if n=='north':
        for (x,y) in [(32,37),(31,38),(33,38),(30,39),(34,39),(31,40),(33,40),(32,41),(32,39)]:
            if a[y,x,3]: a[y,x,:3]=(188,198,178)
    Image.fromarray(a).save(OUT+f'troll_{n}.png')
s=Image.new('RGB',(64*6*4,64*6*2),(48,46,60))
for i,n in enumerate(dirs):
    im=Image.open(OUT+f'troll_{n}.png').convert('RGBA'); b=Image.new('RGBA',im.size,(48,46,60,255)); b.alpha_composite(im)
    s.paste(b.convert('RGB').resize((384,384),Image.NEAREST),((i%4)*384,(i//4)*384))
s.save('/tmp/t2/troll8_sheet.png')
