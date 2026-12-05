"""Rocky screen border by code from PixelLab stone textures: 4 corners (32 px), top/bottom/left/right edges (64 long, tileable, 3 variants), jagged inner edge, faint warm rim, transparent centre; mock screen 206x458 shown x2. python3 art/pixellab-border/build.py"""
import json,os,random
import numpy as np
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
J=json.load(open('art/pixellab-border/jobs.json'))
def tex(k):return Image.open(f'art/pixellab-border/raw/{k}_{len(J[k])-1}/get_image_0.png').convert('RGB')
def dark(im,f=0.62):
    a=np.array(im).astype(float)*f;a[...,2]*=1.04;return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
r=random.Random(11);R=[r.randint(0,9) for _ in range(16)]
def D(s):                                    # periodic (64) jagged inner edge depth, in px
    s%=64;return 9+R[s//4]+(1 if (s%4)==1 else 0)-(1 if (s%4)==3 else 0)
RIM=H('7A4841');RIM2=H('4D2B32');DEEP=H('090A14')
def strip(src,shift):
    """a 64 x 24 seamless rock strip: a 32 px wide slice of the texture mirrored."""
    t=dark(src);a=t.crop((shift,0,shift+32,28)) if shift+32<=64 else t.crop((0,0,32,28))
    s=Image.new('RGB',(64,28));s.paste(a,(0,0));s.paste(a.transpose(Image.FLIP_LEFT_RIGHT),(32,0));return s
def edge_top(src,shift,phase=40):
    st=strip(src,shift);out=Image.new('RGBA',(64,28),(0,0,0,0));p=out.load();q=st.load()
    for i in range(64):
        d=D(phase+i)
        for y in range(min(d,28)):
            c=q[i,y]
            if y>=d-2:c=RIM if (i+y)%2==0 and y==d-1 else RIM2 if y>=d-1 else tuple(int(v*0.8) for v in c)
            p[i,y]=c+(255,)
    return out
def corner(src,shift=0):
    t=dark(src).crop((0,0,40,40));out=Image.new('RGBA',(40,40),(0,0,0,0));p=out.load();q=t.load()
    rr=random.Random(3)
    for y in range(40):
        for x in range(40):
            rock=y<D(x) or x<D(y) or ((x*x+y*y)**.5<38+(1 if (x+y)%5==0 else 0)-(2 if (x*y)%7==0 else 0))
            if not rock:continue
            # inner edge test: any neighbour (right/down) not rock => rim
            def isr(xx,yy):return yy<D(xx) or xx<D(yy) or ((xx*xx+yy*yy)**.5<38+(1 if (xx+yy)%5==0 else 0)-(2 if (xx*yy)%7==0 else 0))
            c=q[x,y]
            if not isr(x+1,y+1):c=RIM if (x+y)%2==0 else RIM2
            p[x,y]=c+(255,)
    return out
os.makedirs('art/pixellab-border/final',exist_ok=True)
V=[('a_main',tex('b'),0),('b_var',tex('c'),0),('c_var',tex('b'),32)]
tops={}
for n,src,sh in V:
    e=edge_top(src,sh);tops[n]=e
    e.save(f'art/pixellab-border/final/border_edge_top_{n}.png')
    e.transpose(Image.FLIP_TOP_BOTTOM).save(f'art/pixellab-border/final/border_edge_bottom_{n}.png')
    e.rotate(90,expand=True).transpose(Image.FLIP_LEFT_RIGHT).transpose(Image.FLIP_LEFT_RIGHT).save(f'art/pixellab-border/final/border_edge_left_{n}.png')
    e.rotate(-90,expand=True).save(f'art/pixellab-border/final/border_edge_right_{n}.png')
c=corner(tex('b'))
for nm,im in(('tl',c),('tr',c.transpose(Image.FLIP_LEFT_RIGHT)),('bl',c.transpose(Image.FLIP_TOP_BOTTOM)),('br',c.transpose(Image.FLIP_LEFT_RIGHT).transpose(Image.FLIP_TOP_BOTTOM))):im.save(f'art/pixellab-border/final/border_corner_{nm}.png')
# the left edge must be the top edge turned so that the rock is at the left: rotate(90) of a top-rock tile puts rock at the left
for n,_,_ in V:
    t=tops[n];t.rotate(90,expand=True).save(f'art/pixellab-border/final/border_edge_left_{n}.png');t.rotate(-90,expand=True).save(f'art/pixellab-border/final/border_edge_right_{n}.png')
# mock screen 206x458
W,Hh=206,458;scr=Image.new('RGBA',(W,Hh),H('202E37')+(255,));d=ImageDraw.Draw(scr)
for y in range(Hh):d.line([(0,y),(W,y)],fill=tuple(int(v) for v in np.array(H('202E37'))*(0.7+0.5*y/Hh))+(255,))
d.rectangle([40,150,166,300],fill=H('E7D5B3')+(255,),outline=H('151D28'));d.text((72,215),'screen content',fill=H('151D28')+(255,))
names=['a_main','b_var','c_var'];rr=random.Random(2)
def L(n,side):return Image.open(f'art/pixellab-border/final/border_edge_{side}_{n}.png').convert('RGBA')
x=40
while x<W-40:
    n=rr.choice(names);t=L(n,'top');tb=L(n,'bottom');w=min(64,W-40-x);scr.alpha_composite(t.crop((0,0,w,28)),(x,0));scr.alpha_composite(tb.crop((0,0,w,28)),(x,Hh-28));x+=64
y=40
while y<Hh-40:
    n=rr.choice(names);l=L(n,'left');rg=L(n,'right');h=min(64,Hh-40-y);scr.alpha_composite(l.crop((0,0,28,h)),(0,y));scr.alpha_composite(rg.crop((0,0,28,h)),(W-28,y));y+=64
for nm,pos in(('tl',(0,0)),('tr',(W-40,0)),('bl',(0,Hh-40)),('br',(W-40,Hh-40))):scr.alpha_composite(Image.open(f'art/pixellab-border/final/border_corner_{nm}.png').convert('RGBA'),pos)
Image.alpha_composite(Image.new('RGBA',scr.size,(0,0,0,255)),scr).convert('RGB').resize((W*2,Hh*2),Image.NEAREST).save('docs/art/boards/border-mock-screen.png')
# contact sheet
C=Image.new('RGB',(900,330),(40,42,54));dd=ImageDraw.Draw(C);x=6
for nm in('tl','tr','bl','br'):
    im=Image.open(f'art/pixellab-border/final/border_corner_{nm}.png');C.paste(im.resize((96,96),Image.NEAREST),(x,20),im.resize((96,96),Image.NEAREST));dd.text((x,4),'corner '+nm,fill='white');x+=104
x=6
for n in names:
    for side in('top','left'):
        im=Image.open(f'art/pixellab-border/final/border_edge_{side}_{n}.png');s=im.resize((im.width*2,im.height*2),Image.NEAREST)
        px=(x,140) if side=='top' else (x+140,140)
    x+=0
yy=140
for n in names:
    im=Image.open(f'art/pixellab-border/final/border_edge_top_{n}.png');s=im.resize((im.width*3,im.height*3),Image.NEAREST);C.paste(s,(6,yy),s);dd.text((6,yy-12),'top '+n+' (x3)',fill='white')
    il=Image.open(f'art/pixellab-border/final/border_edge_left_{n}.png');s2=il.resize((il.width*2,il.height*2),Image.NEAREST);C.paste(s2,(260+names.index(n)*70,yy-12),s2)
    yy+=62
C.save('docs/art/boards/border-pieces.png');print('ok')
