"""Rocky frame v2 by code from the real Tower background stone (fight_band2_scene and tower_band1 wall crops), big irregular masses, lit inner edge, faint warm rim; one 180x400 frame (x2.29 on a 412 phone) + mock over the real backgrounds next to v1. python3 art/pixellab-border/build2.py"""
import math,random,os,subprocess
import numpy as np
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
os.makedirs('/tmp/bg',exist_ok=True)
for f in('tower_band1','fight_band2_scene'):
    if not os.path.exists(f'/tmp/bg/{f}.png'):open(f'/tmp/bg/{f}.png','wb').write(subprocess.run(['git','show',f'origin/main:assets/visuals/tower_ink/{f}.png'],capture_output=True).stdout)
W,Hh=180,400
def wall(f,box):
    im=Image.open(f'/tmp/bg/{f}.png').convert('RGB').crop(box);return im.resize((im.width//2,im.height//2),Image.NEAREST)
t1=wall('fight_band2_scene',(0,0,120,260));t2=wall('fight_band2_scene',(250,0,360,260));t3=wall('tower_band1',(0,300,60,560))
def mir(im,w,h):
    out=Image.new('RGB',(w,h));
    for y in range(0,h,im.height):
        for x in range(0,w,im.width):
            t=im
            if (x//im.width)%2:t=t.transpose(Image.FLIP_LEFT_RIGHT)
            if (y//im.height)%2:t=t.transpose(Image.FLIP_TOP_BOTTOM)
            out.paste(t,(x,y))
    return out
def smooth(r,L,amp,step):
    k=[r.uniform(-1,1) for _ in range(L//step+3)];o=[]
    for i in range(L):
        a=i/step;j=int(a);f=a-j;f=f*f*(3-2*f);o.append(k[j]*(1-f)+k[j+1]*f)
    return np.array(o)*amp
def frame(seed=4,base=13,amp=10):
    r=random.Random(seed)
    top=base+smooth(r,W,amp,18)+smooth(r,W,3,5);bot=base+smooth(r,W,amp,18)+smooth(r,W,3,5)
    lf=base-2+smooth(r,Hh,amp,22)+smooth(r,Hh,3,5);rt=base-2+smooth(r,Hh,amp,22)+smooth(r,Hh,3,5)
    def rock(x,y):
        if x<0 or y<0 or x>=W or y>=Hh:return True
        if y<top[x] or (Hh-1-y)<bot[x] or x<lf[y] or (W-1-x)<rt[y]:return True
        for cx,cy in((0,0),(W-1,0),(0,Hh-1),(W-1,Hh-1)):
            if math.hypot(x-cx,y-cy)<46+5*math.sin(x*.55+y*.4)+3*math.sin(x*.21-y*.33):return True
        return False
    M=np.array([[rock(x,y) for x in range(W)] for y in range(Hh)])
    tex=np.array(mir(t1,W,Hh));tex2=np.array(mir(t2,W,Hh));tex3=np.array(mir(t3,W,Hh))
    out=np.zeros((Hh,W,4),np.uint8)
    for y in range(Hh):
        for x in range(W):
            if not M[y,x]:continue
            side=min(x,W-1-x)<min(y,Hh-1-y)
            c=tex[y,x] if (x//45+y//70)%3==0 else tex2[y,x] if (x//45+y//70)%3==1 else tex3[y,x]
            c=np.array(c,float)*0.36
            # depth to the inner edge (how many px of rock separate this px from the opening), for the lit edge
            d=0
            while d<6 and M[min(Hh-1,max(0,y+(d if not side else 0)*(1 if y<Hh//2 else -1))),min(W-1,max(0,x+(d if side else 0)*(1 if x<W//2 else -1)))]:d+=1
            if d<=1:c=np.array(H('AD7757'))*(1.0 if (x+y)%2==0 else 0.75)       # warm rim
            elif d==2:c=np.array(H('819796'))*0.8+c*0.2                      # lit edge, the backgrounds' grey light
            elif d==3:c=np.array(H('394A50'))*0.9+c*0.3
            elif d==4:c=c*1.6+8
            out[y,x,:3]=np.clip(c,0,255);out[y,x,3]=255
    return Image.fromarray(out)
fr=frame()
fr.save('art/pixellab-border/final/border_frame_v2.png');fr.resize((W*2,Hh*2),Image.NEAREST).save('art/pixellab-border/final/border_frame_v2_x2.png')
# mock: over real backgrounds, v2 next to v1 (the pieces mock at 206x458 -> 412x916)
def bg(f):
    im=Image.open(f'/tmp/bg/{f}.png').convert('RGB');s=915/im.height;im=im.resize((round(im.width*s),915),Image.NEAREST);x=(im.width-412)//2;return im.crop((x,0,x+412,915))
v1=Image.open('docs/art/boards/border-mock-screen.png').convert('RGBA')
B=Image.new('RGB',(4*212+8,470),(30,32,42));d=ImageDraw.Draw(B)
# v1 frame alone: take alpha from a keyed copy of the v1 mock is not possible; rebuild v1 overlay by the saved pieces
import importlib.util
def v1_overlay():
    sp='art/pixellab-border/final/';W1,H1=206,458;scr=Image.new('RGBA',(W1,H1),(0,0,0,0));rr=random.Random(2);names=['a_main','b_var','c_var']
    L=lambda n,s:Image.open(f'{sp}border_edge_{s}_{n}.png').convert('RGBA')
    x=40
    while x<W1-40:
        n=rr.choice(names);w=min(64,W1-40-x);scr.alpha_composite(L(n,'top').crop((0,0,w,28)),(x,0));scr.alpha_composite(L(n,'bottom').crop((0,0,w,28)),(x,H1-28));x+=64
    y=40
    while y<H1-40:
        n=rr.choice(names);h=min(64,H1-40-y);scr.alpha_composite(L(n,'left').crop((0,0,28,h)),(0,y));scr.alpha_composite(L(n,'right').crop((0,0,28,h)),(W1-28,y));y+=64
    for nm,pos in(('tl',(0,0)),('tr',(W1-40,0)),('bl',(0,H1-40)),('br',(W1-40,H1-40))):scr.alpha_composite(Image.open(f'{sp}border_corner_{nm}.png').convert('RGBA'),pos)
    return scr.resize((412,916),Image.NEAREST)
ov1=v1_overlay();ov2=fr.resize((412,915),Image.NEAREST)
col=0
for f in('tower_band1','fight_band2_scene'):
    for lab,ov in(('current (v1)',ov1),('new (v2)',ov2)):
        base=bg(f).convert('RGBA');base.alpha_composite(ov.crop((0,0,412,915)));im=base.convert('RGB').resize((206,458),Image.NEAREST);B.paste(im,(4+col*212,16));d.text((4+col*212,2),f.replace('fight_','').replace('_scene','')+' '+lab,fill='white');col+=1
B.save('docs/art/boards/border-v2-compare.png');print(B.size)
