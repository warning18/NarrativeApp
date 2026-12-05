"""Rocky border v3: 9-slice pieces cut by code, built from the real Tower stone: 4 corners 52x52 and tileable top/bottom (96x32) and left/right (32x96) edges with a periodic (96) jagged inner edge, lit edge and warm rim; composed for any screen size. Mock at 412x915 and 360x640 over tower_band1 and fight_band2_scene. python3 art/pixellab-border/build3.py"""
import math,random,os,subprocess
import numpy as np
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
for f in('tower_band1','fight_band2_scene'):
    if not os.path.exists(f'/tmp/bg/{f}.png'):
        os.makedirs('/tmp/bg',exist_ok=True);open(f'/tmp/bg/{f}.png','wb').write(subprocess.run(['git','show',f'origin/main:assets/visuals/tower_ink/{f}.png'],capture_output=True).stdout)
P=96;CS=52
def wall(f,box):
    im=Image.open(f'/tmp/bg/{f}.png').convert('RGB').crop(box);return np.array(im.resize((im.width//2,im.height//2),Image.NEAREST))
T=[wall('fight_band2_scene',(0,0,100,200)),wall('fight_band2_scene',(250,0,350,200)),wall('tower_band1',(0,300,100,500))]  # 50x100 each
def periodic(r,amp,harm):
    ph=[r.uniform(0,6.28) for _ in harm];a=[r.uniform(.5,1) for _ in harm]
    return lambda s:amp*sum(a[i]*math.sin(2*math.pi*harm[i]*s/P+ph[i]) for i in range(len(harm)))/sum(a)
r=random.Random(7);Dt=periodic(r,1,[1,2,3,5]);Dl=periodic(r,1,[1,2,4,6])
def top_depth(x):return 19+10*Dt(x)+(1 if x%4==1 else 0)-(1 if x%4==3 else 0)
def left_depth(y):return 17+10*Dl(y)+(1 if y%4==1 else 0)-(1 if y%4==3 else 0)
N=360                                      # canvas for the top-left quadrant
def mask():
    M=np.zeros((N,N),bool)
    for y in range(N):
        for x in range(N):
            M[y,x]=y<top_depth(x) or x<left_depth(y) or math.hypot(x,y)<46+4*math.sin(x*.55+y*.4)+3*math.sin(x*.21-y*.33)
    return M
M=mask()
def erode(M,k):
    E=M.copy()
    for _ in range(k):
        Pd=np.pad(E,1,constant_values=True)                       # outside the canvas on the top/left is rock; right/bottom is open
        Pd[:,-1]=False;Pd[-1,:]=False
        E=E&Pd[:-2,1:-1]&Pd[2:,1:-1]&Pd[1:-1,:-2]&Pd[1:-1,2:]
    return E
depth=np.zeros((N,N),int)
cur=M.copy()
for k in range(1,8):
    nxt=erode(cur,1);depth[cur&~nxt]=k;cur=nxt
depth[cur]=8
def texpix(x,y):
    sec=((x%P)//(P//2)+ (y//64))%3;t=T[sec];u=(x%P)%(P//2) if (x%P)<P//2 else P-1-(x%P);u=u%t.shape[1]
    return t[y%t.shape[0],u]
RIMc=np.array(H('AD7757'),float);LIT=np.array(H('819796'),float);MID=np.array(H('394A50'),float)
img=np.zeros((N,N,4),np.uint8)
for y in range(N):
    for x in range(N):
        if not M[y,x]:continue
        c=np.array(texpix(x,y),float)*0.36;d=depth[y,x]
        if d<=1:c=RIMc*(0.85 if d==1 else 0.6)
        elif d==2:c=LIT*0.8+c*0.2
        elif d==3:c=MID*0.9+c*0.3
        elif d==4:c=c*1.6+8
        img[y,x,:3]=np.clip(c,0,255);img[y,x,3]=255
big=Image.fromarray(img)
os.makedirs('art/pixellab-border/final',exist_ok=True);S='art/pixellab-border/final/'
corner=big.crop((0,0,CS,CS));top=big.crop((CS,0,CS+P,32));left=big.crop((0,CS,32,CS+P))
FL=Image.FLIP_LEFT_RIGHT;FT=Image.FLIP_TOP_BOTTOM
for nm,im in(('tl',corner),('tr',corner.transpose(FL)),('bl',corner.transpose(FT)),('br',corner.transpose(FL).transpose(FT))):im.save(S+f'border3_corner_{nm}.png')
top.save(S+'border3_edge_top.png');top.transpose(FT).save(S+'border3_edge_bottom.png');left.save(S+'border3_edge_left.png');left.transpose(FL).save(S+'border3_edge_right.png')
def compose(W,Hh):
    o=Image.new('RGBA',(W,Hh),(0,0,0,0))
    def run(img,x0,x1,y,horiz,flipEnd):
        pass
    x=CS
    while x<W-CS:
        w=min(P,W-CS-x);o.alpha_composite(top.crop((0,0,w,32)),(x,0));o.alpha_composite(top.transpose(FT).crop((0,0,w,32)),(x,Hh-32));x+=P
    y=CS
    while y<Hh-CS:
        h=min(P,Hh-CS-y);o.alpha_composite(left.crop((0,0,32,h)),(0,y));o.alpha_composite(left.transpose(FL).crop((0,0,32,h)),(W-32,y));y+=P
    for im,pos in((corner,(0,0)),(corner.transpose(FL),(W-CS,0)),(corner.transpose(FT),(0,Hh-CS)),(corner.transpose(FL).transpose(FT),(W-CS,Hh-CS))):o.alpha_composite(im,pos)
    return o
def bg(f,w,h):
    im=Image.open(f'/tmp/bg/{f}.png').convert('RGB');s=max(w/im.width,h/im.height);im=im.resize((round(im.width*s),round(im.height*s)),Image.NEAREST);x=(im.width-w)//2;return im.crop((x,0,x+w,h))
B=Image.new('RGB',(4*(412//2+6)+(360//2+6)*0,460),(30,32,42));B=Image.new('RGB',(4*212+4*186,470),(30,32,42));d=ImageDraw.Draw(B);x0=4
for f in('tower_band1','fight_band2_scene'):
    for (pw,ph) in((412,915),(360,640)):
        fr=compose(round(pw/2),round(ph/2)).resize((pw,ph),Image.NEAREST);base=bg(f,pw,ph).convert('RGBA');base.alpha_composite(fr)
        im=base.convert('RGB').resize((pw//2,ph//2),Image.NEAREST);B.paste(im,(x0,16));d.text((x0,2),f'{f.replace("fight_","").replace("_scene","")} {pw}x{ph} (half size)',fill='white');x0+=pw//2+6
B.save('docs/art/boards/border-v3-mock.png')
# contact sheet of the pieces
C=Image.new('RGB',(760,330),(60,62,76));dd=ImageDraw.Draw(C);x=6
for nm in('tl','tr','bl','br'):
    im=Image.open(S+f'border3_corner_{nm}.png');C.paste(im.resize((104,104),Image.NEAREST),(x,18),im.resize((104,104),Image.NEAREST));dd.text((x,3),'corner '+nm,fill='white');x+=112
for i,(nm,im) in enumerate((('edge top (96x32)',top),('edge left (32x96)',left))):
    s=im.resize((im.width*3,im.height*3),Image.NEAREST) if i==0 else im.resize((im.width*2,im.height*2),Image.NEAREST);C.paste(s,(6+i*310,140),s);dd.text((6+i*310,126),nm,fill='white')
C.save('docs/art/boards/border-v3-pieces.png');print(B.size)
