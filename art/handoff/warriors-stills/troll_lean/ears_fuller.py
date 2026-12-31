from PIL import Image
import numpy as np
R='/home/user/NarrativeApp/art/handoff/warriors-stills/troll_lean/'
for name in ('60','45'):
    im=Image.open(R+f'finished_C_4_horns{name}.png').convert('RGBA'); a=np.array(im); H,W=a.shape[:2]
    # skin colours sampled from the face
    skin=tuple(int(v) for v in a[19,31,:3]); print(name,'skin',skin)
    MID=skin; LIGHT=tuple(min(255,int(v*1.22)+6) for v in skin); SH=tuple(int(v*0.72) for v in skin); INK=(1,2,6)
    rows={19:(23,26),18:(22,26),17:(21,25),16:(21,24),15:(21,23),14:(20,22)}
    def ivory0(c): r,g,b=[int(v) for v in c]; return r>=110 and g>=95 and b>=70 and r>=g>=b and 25<=(r-b)<=75
    def P(x,y,c):
        if a[y,x,3] and ivory0(a[y,x,:3]): return
        a[y,x]=(*c,255)
    top={}
    for y,(l,r) in rows.items():
        for x in range(l,r+1):
            for X in (x,63-x): P(X,y,SH if x>=r-1 else MID)
            top[x]=min(top.get(x,99),y)
    for x,y in top.items():
        for X in (x,63-x): P(X,y,LIGHT)
    for y,(l,r) in rows.items():
        for X in (l-1,63-(l-1)): 
            if a[y,X,3]==0 or tuple(a[y,X,:3])!=INK: P(X,y,INK)
    for x,y in top.items():
        for X in (x,63-x):
            if a[y-1,X,3]==0: P(X,y-1,INK)
    # even ink around every ivory horn pixel
    def ivory(c): r,g,b=[int(v) for v in c]; return r>=110 and g>=95 and b>=70 and r>=g>=b and 25<=(r-b)<=75
    for y in range(0,18):
        for x in range(W):
            if a[y,x,3]==0:
                for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                    u,v=x+dx,y+dy
                    if 0<=u<W and 0<=v<H and a[v,u,3] and ivory(a[v,u,:3]): a[y,x]=(*INK,255); break
    Image.fromarray(a).save(R+f'finished_C_4_horns{name}.png')
