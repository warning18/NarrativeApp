from PIL import Image
import numpy as np
from collections import Counter
R='/home/user/NarrativeApp/art/handoff/warriors-stills/'
src=Image.open(R+'troll_lean/finished_C_4.png').convert('RGBA')
def isivory(c): 
    r,g,b=c; return r>=110 and g>=95 and b>=70 and r>=g>=b and (r-b)>=25 and (r-b)<=75
def reduce(patch,s):
    h,w=patch.shape[:2]; th=max(1,round(h*s)); tw=max(1,round(w*s)); out=np.zeros((th,tw,4),np.uint8)
    for j in range(th):
        for i in range(tw):
            y0,y1=j*h/th,(j+1)*h/th; x0,x1=i*w/tw,(i+1)*w/tw; c=Counter()
            for y in range(int(y0),min(h,int(np.ceil(y1)))):
                for x in range(int(x0),min(w,int(np.ceil(x1)))):
                    p=tuple(int(v) for v in patch[y,x]); c[p]+= (1 if p[3] else 0.6)
            out[j,i]=c.most_common(1)[0][0]
    return out
def make(s,dy):
    a=np.array(src); H,W=a.shape[:2]
    mask=np.zeros((H,W),bool)
    for y in range(0,18):
        for x in range(W):
            if a[y,x,3] and isivory(tuple(int(v) for v in a[y,x,:3])): mask[y,x]=True
    # old outline: dark pixels touching the horn, not touching skin/ear
    old=mask.copy()
    for y in range(0,18):
        for x in range(W):
            if a[y,x,3] and not mask[y,x] and sum(int(v) for v in a[y,x,:3])<140:
                nb=[(x+dx,y+dy) for dx in(-1,0,1) for dy in(-1,0,1)]
                if any(0<=u<W and 0<=v<H and mask[v,u] for u,v in nb): old[y,x]=True
    new=a.copy(); new[old]=0
    for side in (0,1):
        xs=[x for x in range(W) if (x<32)==(side==0) and mask[:,x].any()]
        sub=mask.copy(); sub[:,:32 if side==1 else 0]=False if side==1 else sub[:,:0]
        m=np.zeros((H,W),bool)
        for y in range(H):
            for x in range(W):
                if mask[y,x] and ((x<32)==(side==0)): m[y,x]=True
        ys,xs2=np.where(m); y0,y1,x0,x1=ys.min(),ys.max(),xs2.min(),xs2.max()
        patch=a[y0:y1+1,x0:x1+1].copy(); patch[~m[y0:y1+1,x0:x1+1]]=0
        sm=reduce(patch,s); th,tw=sm.shape[:2]
        rootx=x1 if side==0 else x0; rooty=y1
        nx=(rootx-tw+1) if side==0 else rootx; ny=rooty-th+1+dy
        for j in range(th):
            for i in range(tw):
                if sm[j,i,3]: new[ny+j,nx+i]=sm[j,i]
        # outline
        for j in range(-1,th+1):
            for i in range(-1,tw+1):
                y=ny+j;x=nx+i
                if 0<=y<H and 0<=x<W and new[y,x,3]==0:
                    for dx,dy2 in((1,0),(-1,0),(0,1),(0,-1)):
                        u,v=x+dx,y+dy2
                        if 0<=u<W and 0<=v<H and new[v,u,3] and isivory(tuple(int(t) for t in new[v,u,:3])): new[y,x]=(1,2,6,255); break
    # remove isolated stray pixels left from the old tips
    for y in range(0,20):
        for x in range(W):
            if new[y,x,3] and not any(0<=x+dx<W and 0<=y+dy<H and new[y+dy,x+dx,3] for dx in(-1,0,1) for dy in(-1,0,1) if (dx,dy)!=(0,0)): new[y,x]=0
    return Image.fromarray(new)
for s,name,dy in ((0.6,'60',1),(0.45,'45',2)):
    im=make(s,dy); im.save(R+f'troll_lean/finished_C_4_horns{name}.png'); print(name,im.getbbox())
