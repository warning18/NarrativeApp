"""Assemble the 6-frame pouch tear strip (300x520 logical) from UX-2's blank card and the painted jagged tear (edge_0.png). python3 art/pixellab-pouchtear/assemble.py"""
import numpy as np,random,os
from PIL import Image,ImageDraw
random.seed(3)
card=Image.open('art/pixellab-pouchtear/src/card_122x262.png').convert('RGBA')
a0=np.array(card);a0[...,3]=np.where(a0[...,3]>=128,255,0);card=Image.fromarray(a0)
cw,ch=card.size
edge=np.array(Image.open('art/pixellab-pouchtear/raw/edge_0.png').convert('RGBA'))
raw=[]
for y in range(ch):
    sy=min(255,int(y*256/ch));row=np.where(edge[sy,:,3]>0)[0]
    raw.append((row.mean()-16) if len(row) else (raw[-1] if raw else 0))
raw=np.array(raw)
# a ragged path: the painted crack's wobble x 2.2 plus a stepped random walk, kept within +-7 px
walk=np.cumsum([random.choice([-2,-1,0,0,1,2]) for _ in range(ch)]);walk=walk-np.linspace(walk[0],walk[-1],ch)
jag=np.clip(raw*2.2+walk*0.8,-7,7).round().astype(int)
W,H=300,520;X0=(W-cw)//2;cx=cw//2
INK=(9,10,20,255);PAPER=(231,225,205,255);BEIGE=(201,194,166,255);SH=(40,40,58,255)
def halves(gap):
    ca=np.array(card);la=np.zeros_like(ca);ra=np.zeros_like(ca)
    for y in range(ch):
        c=cx+jag[y]
        for x in range(cw):
            if ca[y,x,3]==0:continue
            if x<c-gap/2:la[y,x]=ca[y,x]
            elif x>=c+gap/2:ra[y,x]=ca[y,x]
    for arr,side in ((la,-1),(ra,1)):
        for y in range(ch):
            xs=np.where(arr[y,:,3]>0)[0]
            if len(xs)==0:continue
            ex=xs.max() if side==-1 else xs.min()
            arr[y,ex]=SH
            ix=ex-side
            if 0<=ix<cw:arr[y,ix]=PAPER
            if random.random()<0.45:
                for k in range(1,random.choice([2,3,4])):
                    xx=ex+side*k
                    if 0<=xx<cw and arr[y,xx,3]==0:arr[y,xx]=PAPER if k<3 else BEIGE
    return Image.fromarray(la),Image.fromarray(ra)
def place(img,dx,dy,rot):
    c=Image.new('RGBA',(W,H),(0,0,0,0));t=img.rotate(rot,resample=Image.NEAREST,expand=True)
    c.alpha_composite(t,(int(X0+dx-(t.width-cw)/2),int(dy-(t.height-ch)/2)))
    a=np.array(c);a[...,3]=np.where(a[...,3]>=128,255,0);return Image.fromarray(a)
frames=[]
f=Image.new('RGBA',(W,H));f.alpha_composite(card,(X0,0));frames.append(f)
f=Image.new('RGBA',(W,H));f.alpha_composite(card,(X0,0));d=ImageDraw.Draw(f)
for y in range(int(ch*0.62)):
    x=X0+cx+jag[y];d.line((x-1,y,x+1,y),fill=INK)
    if y%9==0:d.line((x,y,x+random.choice([-4,-3,3,4]),y+2),fill=INK)
frames.append(f)
L,R=halves(5);f=Image.new('RGBA',(W,H));d=ImageDraw.Draw(f)
for y in range(ch):
    c=X0+cx+jag[y];d.line((c-3,y,c+2,y),fill=INK)
f.alpha_composite(place(L,-2,0,0));f.alpha_composite(place(R,2,0,0));frames.append(f)
for gap,dx,dy,rot in ((6,14,6,3),(6,36,26,7),(6,62,70,13)):
    L,R=halves(gap);f=Image.new('RGBA',(W,H))
    f.alpha_composite(place(L,-dx,dy,rot));f.alpha_composite(place(R,dx,dy,-rot));frames.append(f)
os.makedirs('art/handoff/pouch-tear',exist_ok=True)
S=Image.new('RGBA',(W*6,H))
for i,fr in enumerate(frames):fr.save(f'art/handoff/pouch-tear/pouch_tear_{i+1}.png');S.paste(fr,(W*i,0))
S.save('art/handoff/pouch-tear/pouch_tear_strip.png')
g=[]
for fr in frames+[frames[-1]]:
    c=Image.new('RGBA',(W,H),(14,14,18,255));c.alpha_composite(fr);g.append(c.convert('P',palette=Image.ADAPTIVE))
g[0].save('docs/art/boards/pouch-tear.gif',save_all=True,append_images=g[1:],duration=160,loop=0)
B=Image.new('RGB',(6*160,280),(14,14,18))
for i,fr in enumerate(frames):
    c=Image.new('RGBA',(W,H),(14,14,18,255));c.alpha_composite(fr);B.paste(c.resize((150,260),Image.NEAREST).convert('RGB'),(i*160+4,10))
B.save('docs/art/boards/pouch-tear-frames.png')
