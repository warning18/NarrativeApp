from PIL import Image
import numpy as np
im=Image.open('/tmp/t2/C_h60b.png').convert('RGBA'); a=np.array(im); H,W=a.shape[:2]
skin=tuple(int(v) for v in a[19,31,:3]); MID=skin; LIGHT=tuple(min(255,int(v*1.22)+6) for v in skin); SH=tuple(int(v*0.72) for v in skin); INK=(1,2,6)
rows={21:(23,26),20:(22,26),19:(21,26),18:(20,25),17:(19,24),16:(19,22),15:(19,20)}
def P(x,y,c): a[y,x]=(*c,255)
for y,(l,r) in rows.items():
    for x in range(l,r+1):
        for X in (x,63-x): P(X,y,SH if x>=r-0 else MID)
for y,(l,r) in rows.items():
    for x in range(l,r+1):
        if y==min(rows) or all(not(yy==y-1 and l2<=x<=r2) for yy,(l2,r2) in rows.items()):
            for X in (x,63-x): P(X,y,LIGHT)
def ink_around(x,y):
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
        u,v=x+dx,y+dy
        if a[v,u,3]==0: a[v,u]=(*INK,255)
for y,(l,r) in rows.items():
    for x in range(l,r+1):
        for X in (x,63-x): ink_around(X,y)
Image.fromarray(a).save('/tmp/t2/C_fixed2.png')
S=10
b=Image.new('RGBA',(64,64),(24,22,32,255)); b.alpha_composite(Image.fromarray(a))
o=Image.new('RGB',(40*S+80,30*S),(24,22,32)); o.paste(b.crop((12,0,52,30)).convert('RGB').resize((40*S,30*S),Image.NEAREST),(0,0)); o.paste(b.crop((12,0,52,30)).convert('RGB'),(40*S+20,0)); o.save('/tmp/hn4.png')
