"""Rocky border v5: ANCIENT RUINS in the Tower's stone, by code. 9-slice kit: 4 corners 52x52 (a broken column drum on a slab) and tileable edges 96x28 (two block courses, a carved relief band between them, a stepped broken inner edge, cracks, a little moss and ivy). Same palette and grain as tower_band1 / fight_band2_scene. python3 art/pixellab-border/build4.py"""
import os,random,subprocess,math
import numpy as np
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
for f in('tower_band1','fight_band2_scene'):
    if not os.path.exists(f'/tmp/bg/{f}.png'):
        os.makedirs('/tmp/bg',exist_ok=True);open(f'/tmp/bg/{f}.png','wb').write(subprocess.run(['git','show',f'origin/main:assets/visuals/tower_ink/{f}.png'],capture_output=True).stdout)
P=96;ET=20;CS=40
INK=H('090A14');SEAM=H('10141F');FACE=[H('202E37'),H('27383F'),H('2D4048')];HI=H('577277');LIT=H('819796');SH=H('151D28');REL=H('151D28');RELH=H('394A50')
RIM=H('AD7757');MOSS=[H('19332D'),H('25562E'),H('468232')]
def blank(w,h):return Image.new('RGBA',(w,h),(0,0,0,0))
def block(px,x0,y0,x1,y1,r,hi=True):
    """one cut stone block: face with grain, a light top-left bevel, a dark bottom-right bevel, a seam outline."""
    for y in range(y0,y1):
        for x in range(x0,x1):
            if not(0<=x<px.shape[1] and 0<=y<px.shape[0]):continue
            c=FACE[(r.random()<.25)+(r.random()<.12)]
            if y==y0:c=HI
            elif y==y0+1 and hi:c=H('394A50')
            elif y==y1-1 or x==x1-1:c=SH
            elif x==x0:c=SEAM
            px[y,x]=c+(255,)
def edge_top(seed=5):
    r=random.Random(seed);a=np.zeros((ET,P,4),np.uint8)
    # course 1: big blocks, outer side (y 0..9); seams at 0, 31, 58
    c1=[0,31,58,P]
    for i in range(3):block(a,c1[i],0,c1[i+1],6,r)
    # carved relief band y 10..16: a recessed strip with a Greek-key meander, period 8
    for y in range(6,13):
        for x in range(P):a[y,x]=REL+(255,)
    key=["11111110","10000010","10111010","10100010","10101110","10100000","11111111"]
    for y in range(7):
        for x in range(P):
            if key[y][x%8]=='1':a[6+y,x]=RELH+(255,)
    for x in range(P):a[6,x]=SEAM+(255,);a[12,x]=SEAM+(255,)
    # course 2 (inner side) y 17..: blocks with seams at 14, 44, 76; each ends at a different depth (a broken, stepped inner edge)
    c2=[14,44,76,14+P];ends=[19,18,20]
    for i in range(3):
        x0=c2[i];x1=c2[i+1]
        for dx in range(x0,x1):
            x=dx%P
            for y in range(13,ends[i]):
                b=np.zeros((1,1,4),np.uint8);rr=random.Random(x*31+y)
                c=FACE[(rr.random()<.25)+(rr.random()<.12)]
                if y==13:c=HI
                elif y==14:c=H('394A50')
                if dx==x0:c=SEAM
                if dx==x1-1:c=SH
                a[y,x]=c+(255,)
        # chipped corner on the right-bottom of some blocks
        for k in range(3):
            xx=(x1-1-k)%P
            for yy in range(ends[i]-1-(2-k),ends[i]):a[yy,xx]=(0,0,0,0)
    # the lit inner edge: the last opaque pixel of each column is light grey, with a faint warm touch
    for x in range(P):
        col=np.where(a[:,x,3]>0)[0]
        if len(col):
            y=col.max();a[y,x]=LIT+(255,) if x%5 else RIM+(255,)
            if y>0 and a[y-1,x,3]>0:a[y-1,x]=HI+(255,)
    # cracks: thin dark diagonals
    for (x,y,L) in ((8,1,5),(50,1,5),(86,13,5),(36,13,5)):
        for k in range(L):
            xx=(x+k//2)%P;yy=y+k
            if yy<ET and a[yy,xx,3]>0:a[yy,xx]=INK+(255,)
    # moss on top of the inner blocks' lit edge and ivy strands hanging past the broken edge
    for x0,L in ((6,8),(40,6),(70,9)):
        for k in range(L):
            x=(x0+k)%P;col=np.where(a[:,x,3]>0)[0];y=col.max()
            a[y,x]=MOSS[1+(k%2)]+(255,);
            if k%3==0 and y+1<ET:a[y+1,x]=MOSS[0]+(255,)
    for x,L in ((22,5),(63,6),(90,4)):
        col=np.where(a[:,x,3]>0)[0];y=col.max()
        for k in range(1,L+1):
            if y+k<ET:a[y+k,x]=(MOSS[1] if k%2 else MOSS[2])+(255,)
    return Image.fromarray(a)
def corner(seed=9):
    r=random.Random(seed);a=np.zeros((CS,CS,4),np.uint8)
    # a square slab, then a broken column drum in front of it
    block(a,0,0,CS,CS,r)
    for y in range(CS):
        for x in range(CS):a[y,x]=FACE[(r.random()<.2)+(r.random()<.1)]+(255,) if 1<y<CS-1 and 1<x<CS-1 else a[y,x]
    cx,cy,R=18,18,15
    for y in range(CS):
        for x in range(CS):
            d=math.hypot(x-cx,y-cy)
            if d<R:
                c=H('27383F')
                if d>R-3:c=H('2D4048')
                elif d>R-5:c=H('151D28')           # a groove
                elif d>R-9:c=H('394A50') if (x<cx and y<cy) else H('2D4048')   # a raised ring, lit top left
                elif d>R-11:c=H('151D28')
                else:c=H('202E37') if d>4 else (H('394A50') if d>2 else H('151D28'))
                if d>R-1.5:c=SEAM
                elif d>R-2.5 and x<cx and y<cy:c=HI
                a[y,x]=c+(255,)
    # a broken inner corner (chipped) and the lit inner edge
    for y in range(CS):
        for x in range(CS):
            if (x+y)>(2*CS-16-int(3*math.sin(x*.6)))+0 and x>20 and y>20:a[y,x]=(0,0,0,0)
    for y in range(CS):
        for x in range(CS):
            if a[y,x,3]>0:
                nb=[(x+1,y),(x,y+1),(x+1,y+1)]
                if any((nx>=CS or ny>=CS or a[ny,nx,3]==0) for nx,ny in nb):a[y,x]=LIT+(255,) if (x+y)%4 else RIM+(255,)
    # moss on the drum and ivy hanging from the chipped edge
    for (x,y) in((10,32),(11,33),(12,33),(13,34),(34,22),(35,23)):a[y,x]=MOSS[1]+(255,)
    return Image.fromarray(a)
FL=Image.FLIP_LEFT_RIGHT;FT=Image.FLIP_TOP_BOTTOM;S='art/pixellab-border/final/'
top=edge_top();left=top.rotate(90,expand=True);cn=corner()
for nm,im in(('tl',cn),('tr',cn.transpose(FL)),('bl',cn.transpose(FT)),('br',cn.transpose(FL).transpose(FT))):im.save(S+f'border5_corner_{nm}.png')
top.save(S+'border5_edge_top.png');top.transpose(FT).save(S+'border5_edge_bottom.png');left.save(S+'border5_edge_left.png');left.transpose(FL).save(S+'border5_edge_right.png')
def compose(W,Hh,E,C,L):
    o=Image.new('RGBA',(W,Hh),(0,0,0,0));x=C
    while x<W-C:
        w=min(P,W-C-x);o.alpha_composite(E.crop((0,0,w,E.height)),(x,0));o.alpha_composite(E.transpose(FT).crop((0,0,w,E.height)),(x,Hh-E.height));x+=P
    y=C
    while y<Hh-C:
        h=min(P,Hh-C-y);o.alpha_composite(L.crop((0,0,L.width,h)),(0,y));o.alpha_composite(L.transpose(FL).crop((0,0,L.width,h)),(W-L.width,y));y+=P
    for im,pos in((C_im,(0,0)),(C_im.transpose(FL),(W-C,0)),(C_im.transpose(FT),(0,Hh-C)),(C_im.transpose(FL).transpose(FT),(W-C,Hh-C))):o.alpha_composite(im,pos)
    return o
C_im=cn
def v3():
    t=Image.open(S+'border3_edge_top.png');l=Image.open(S+'border3_edge_left.png');c=Image.open(S+'border3_corner_tl.png')
    global C_im;old=C_im;C_im=c;o=compose(206,458,t,52,l);C_im=old;return o
def bgimg(f,w,h):
    im=Image.open(f'/tmp/bg/{f}.png').convert('RGB');s=max(w/im.width,h/im.height);im=im.resize((round(im.width*s),round(im.height*s)),Image.NEAREST);x=(im.width-w)//2;return im.crop((x,0,x+w,h))
# board 1: compare v3 and ruins over tower_band1 and fight_band2 at 412
B=Image.new('RGB',(4*212,470),(30,32,42));d=ImageDraw.Draw(B);col=0
for f in('tower_band1','fight_band2_scene'):
    for lab,fr in(('v3 rock',v3()),('v5 thin ruins',compose(206,458,top,CS,left))):
        base=bgimg(f,412,916).convert('RGBA');base.alpha_composite(fr.resize((412,916),Image.NEAREST));B.paste(base.convert('RGB').resize((206,458),Image.NEAREST),(4+col*212,16));d.text((4+col*212,2),f.replace('fight_','').replace('_scene','')+' '+lab+' (half)',fill='white');col+=1
B.save('docs/art/boards/border-v5-compare.png')
# board 2: the ruins around a full Tower screen at 412 (full size) at 412x915, and at 360x640
fr=compose(206,458,top,CS,left).resize((412,916),Image.NEAREST);base=bgimg('fight_band2_scene',412,916).convert('RGBA');base.alpha_composite(fr)
fr2=compose(180,320,top,CS,left).resize((360,640),Image.NEAREST);b2=bgimg('tower_band1',360,640).convert('RGBA');b2.alpha_composite(fr2)
F=Image.new('RGB',(412+360+30,930),(30,32,42));F.paste(base.convert('RGB'),(6,6));F.paste(b2.convert('RGB'),(412+24,6));F.save('docs/art/boards/border-v5-full.png')
Cc=Image.new('RGB',(760,300),(60,62,76));dd=ImageDraw.Draw(Cc);x=6
for nm in('tl','tr','bl','br'):
    im=Image.open(S+f'border5_corner_{nm}.png');Cc.paste(im.resize((104,104),Image.NEAREST),(x,18),im.resize((104,104),Image.NEAREST));dd.text((x,3),'corner '+nm,fill='white');x+=112
s=top.resize((P*3,ET*3),Image.NEAREST);Cc.paste(s,(6,140),s);dd.text((6,126),'edge top 96x28 (x3)',fill='white');Cc.save('docs/art/boards/border-v5-pieces.png');print('ok')
