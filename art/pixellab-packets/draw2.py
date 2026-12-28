"""Packet v2: plump worn parchment, cards attached to the flap, dyed ribbon under the seal, bigger emblems. Code base (init for PixelLab) and final composer.
python3 art/pixellab-packets/draw2.py base   -> art/pixellab-packets/base_code.png (no seal, no ribbon)"""
import sys,os,math,random
sys.path.insert(0,'art/pixellab-packets')
from draw import *
from PIL import Image
import os as _os
W2=int(_os.environ.get('PKW','56'))
SEALR=int(_os.environ.get('SEALR','14'))
CW=(22,34) if W2==56 else (20,32)
CDX=13 if W2==56 else 11
EM2={
'gear':["XXXXXXXXXXXXXX..","XXXXXXXXXXXXXXXX","..XXXXXXXXXXXX..","....XXXXXXXX....","......XXXX......","......XXXX......",".....XXXXXX.....","...XXXXXXXXXX..."],
'supplies':["...XX.........XXX.","...XX.........XXX.","..XXXX........XXX.","...XX........XXXXX","..XXXX.......XXXXX",".XXXXXX......XXXXX",".XXXXXXX.....XXXXX",".XXXXXXX.....XXXXX",".XXXXXXX.....XXXXX","..XXXXX......XXXXX"],
'purse':["...XX.XX..........","....XXXX..........","....XXXX..........","...XXXXXX.........","..XXXXXXXX..oo....",".XXXXXXXXXX.oooo..",".XXXXXXXXXX.oooo..",".XXXXXXXXXXooooo..","..XXXXXXXX..oooo.."],
'gamble':["...XXXXXXXXXX...","..XXXXXXXXXXXX..",".XXXX......XXXX.",".XXXX......XXXX.","...........XXXX.","..........XXXX..","........XXXXX...","......XXXXX.....","......XXXX......","......XXXX......","................","......XXXX......","......XXXX......"],
}
def emb2(kind):
    rows=[r for r in EM2[kind] if r];w=max(len(r) for r in rows)
    im=Image.new('RGBA',(w,len(rows)),(0,0,0,0))
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c=='X':im.putpixel((x,y),(0,0,0,255))
            elif c=='o':im.putpixel((x,y),(255,255,255,255))
    return im
def base_code(tall=0,H=100,seed=11):
    H+=tall;top=11;rnd=random.Random(seed)
    im=Image.new('RGBA',(W2,H),(0,0,0,0));px=im.load()
    mid=(top+H-2)/2;half=(H-2-top)/2
    def inset(y):
        return int(round(2.4*(1-math.sqrt(max(0,1-((y-mid)/half)**2)))))
    # silhouette + shading
    for y in range(top,H-1):
        ins=inset(y)
        for x in range(1+ins,W2-1-ins):
            e=min(x-(1+ins),(W2-2-ins)-x,y-top,H-2-y)
            c=P0
            if x-(1+ins)<=2:c=P1
            if (W2-2-ins)-x<=4:c=P2
            if (W2-2-ins)-x<=2:c=P3
            if H-2-y<=4:c=P2 if (W2-2-ins)-x>2 else P3
            if e<=1 and rnd.random()<0.6:c=P2   # uneven darker edge
            if e<=2 and rnd.random()<0.25:c=P1 if c==P0 else c
            px[x,y]=c
    # outline
    for y in range(top,H-1):
        ins=inset(y);px[1+ins,y]=P5;px[W2-2-ins,y]=P5
    for x in range(1+inset(top),W2-1-inset(top)):px[x,top]=P5
    for x in range(1+inset(H-2),W2-1-inset(H-2)):px[x,H-2]=P5
    # stains
    for _ in range(4):
        cx=rnd.randrange(8,W2-8);cy=rnd.randrange(top+40,H-8);r=rnd.randrange(2,4)
        for y in range(cy-r,cy+r+1):
            for x in range(cx-r,cx+r+1):
                if (x-cx)**2+(y-cy)**2<=r*r and px[x,y][3]>0 and px[x,y]==P0:px[x,y]=P1 if (x+y)%3 else P2
    # folds: lower folds shadow+light
    sx,sy=W2//2,top+32
    for dx in (-1,1):
        pass
    line(im,3,H-3,sx-3,sy+16,P3);line(im,4,H-3,sx-3,sy+17,P1)
    line(im,W2-4,H-3,sx+3,sy+16,P3);line(im,W2-5,H-3,sx+3,sy+17,P1)
    line(im,5,H-3,sx-2,sy+17,P0);line(im,W2-6,H-3,sx+2,sy+17,P0)
    # flap
    for y in range(top+1,sy+8):
        t=(y-top)/(sy+8-top);hh=int((W2-4)/2*(1-t))
        for x in range(sx-hh,sx+hh+1):
            px[x,y]=P1 if x<sx+hh-2 else P2
    line(im,2,top+1,sx,sy+8,P4);line(im,W2-3,top+1,sx,sy+8,P4)
    line(im,3,top+2,sx-1,sy+7,P3);line(im,W2-4,top+2,sx+1,sy+7,P3)
    for _ in range(18):
        x=rnd.randrange(5,W2-6);y=rnd.randrange(sy+14,H-6);px[x,y]=P1 if rnd.random()<.6 else P2
    # cards attached: their edges come out of the flap's top edge (touching it)
    for i in range(3):
        yy=top-2-i*2
        x0=9+i-1;x1=W2-10+i-1
        for x in range(x0,x1+1):px[x,yy]=WHITE;px[x,yy+1]=P4 if i==0 else P5
        px[x0-1,yy]=P5;px[x1+1,yy]=P5
    for x in range(9,W2-9):px[x,top-7]=P5
    return im,(sx,sy)
if __name__=='__main__':
    if sys.argv[1]=='base':
        b,_=base_code();b.save('art/pixellab-packets/base_code.png')
        bg=Image.new('RGBA',b.size,(30,34,48,255));bg.alpha_composite(b);bg.resize((b.width*6,b.height*6),Image.NEAREST).save('/tmp/b2.png')

# ------------------------------------------------------------------ final composer
CREAM=hx('E7D5B3');RED=hx('A53030');REDD=hx('752438');BLK=hx('090A14')
def card_back2(w=22,h=34):
    """TowerCardBack look: black stock, paper frame, a paper hairline, concentric diamonds in paper and red, a red wax seal at the heart."""
    c=Image.new('RGBA',(w,h),BLK);px=c.load()
    for x in range(1,w-1):px[x,0]=CREAM;px[x,h-1]=CREAM
    for y in range(1,h-1):px[0,y]=CREAM;px[w-1,y]=CREAM
    for x in range(3,w-3):px[x,3]=CREAM;px[x,h-4]=CREAM
    for y in range(3,h-3):px[3,y]=CREAM;px[w-4,y]=CREAM
    cx,cy=(w-1)/2,(h-1)/2
    for y in range(4,h-4):
        for x in range(4,w-4):
            d=abs(x-cx)+abs(y-cy)*0.62
            k=int(d)
            if 5<=k<=14 and k%3==0:px[x,y]=CREAM
            elif 5<=k<=14 and k%3==1:px[x,y]=RED
    for y in range(h):
        for x in range(w):
            if (x-cx)**2+(y-cy)**2<=7:px[x,y]=RED if (x-cx)+(y-cy)<1 else REDD
    return c
def ribbon(im,sx,sy,kind,wide=False):
    R=RAMPS[kind];hh=7 if wide else 5
    y0=sy-hh//2
    for y in range(y0,y0+hh):
        for x in range(2,W2-2):
            # follow the plump outline: skip transparent
            if im.getpixel((x,y))[3]==0:continue
            c=R[3]
            if y==y0:c=R[4]
            elif y>=y0+hh-2:c=R[2]
            if (x+y)%7==0 and y not in(y0,y0+hh-1):c=R[2]   # coarse weave
            im.putpixel((x,y),c)
        for x in range(2,W2-2):
            if im.getpixel((x,y0-1))[3]>0 and y==y0:im.putpixel((x,y0-1),R[0])
            if im.getpixel((x,y0+hh))[3]>0 and y==y0+hh-1:im.putpixel((x,y0+hh),R[0])
    # two tails hanging under the seal
    for sgn,(dx,ln) in ((-1,(5,16)),(1,(6,13))):
        for k in range(ln):
            x=sx+sgn*(3+k//3);y=y0+hh+k
            for w in range(3 if not wide else 4):
                xx=x+w-1 if sgn<0 else x+w
                c=R[3] if w<2 else R[2]
                if k>=ln-2 and w==1 and k%2==0:continue   # notched end
                im.putpixel((xx,y),c)
            im.putpixel((x-1 if sgn<0 else x-1,y),R[0]) if False else None
def compose(kind,state='closed',tall=0,emb=None,baseimg=None,wide=False):
    b=Image.open('art/pixellab-packets/raw/'+('b1.png' if W2==56 else ('b46c.png' if tall else 'b46.png'))).convert('RGBA')
    if tall and W2==56:  # add rows: repeat a plain stretch of the middle-lower body
        a=b.crop((0,0,b.width,62));m=b.crop((0,62,b.width,62+tall));c=b.crop((0,62,b.width,b.height))
        nb=Image.new('RGBA',(b.width,b.height+tall),(0,0,0,0));nb.alpha_composite(a,(0,0));nb.alpha_composite(m,(0,62));nb.alpha_composite(c,(0,62+tall));b=nb
    top=11;sx=W2//2;sy=top+32
    if state=='closed' or state=='cracked':
        im=b.copy();ribbon(im,sx,sy,kind,wide)
        L=Image.new('RGBA',(36,36),(0,0,0,0));seal(L,18,18,kind,emb,r=SEALR)
        if state=='closed':im.alpha_composite(L,(sx-18,sy-18));return im
        A,B=split2(L);zig=ZIG
        for yy in range(36):
            k=zig[yy%len(zig)]
            if L.getpixel((18+k,yy))[3]>0:im.putpixel((sx-18+18+k,sy-18+yy),INK)
        im.alpha_composite(A,(sx-18-1,sy-18));im.alpha_composite(B,(sx-18+1,sy-18+1));return im
    # open: flat front panel, a wide flap folded up behind the cards, cards rise from inside (their feet hidden by the front)
    EXTRA=58;H=b.height
    im=Image.new('RGBA',(W2,H+EXTRA),(0,0,0,0));ft=top+EXTRA
    body=b.copy();bp=body.load()
    # the front panel: paint the flap triangle and the card edges over with plain parchment so the top edge is flat
    for y in range(top-9,sy+9):
        t=(y-top)/(sy+8-top);hh=int((W2-4)/2*(1-t)) if y>=top else 0
        for x in range(1,W2-1):
            if y<top:
                bp[x,y]=(0,0,0,0)
            elif abs(x-sx)<=hh:bp[x,y]=P0 if (x+y)%7 else P1
    for x in range(2,W2-2):bp[x,top]=P5
    line(body,3,top+2,sx-4,sy+4,P1);line(body,W2-4,top+2,sx+4,sy+4,P1)
    ribbon(body,sx,sy+14,kind,wide)
    px=im.load();apex=2
    # the flap folded up: a wide triangle, as wide as the packet's top, point upward
    for y in range(apex,ft):
        t=(y-apex)/(ft-apex);hh=int((W2-4)/2*(0.12+0.88*t))
        for x in range(sx-hh,sx+hh+1):
            e=hh-abs(x-sx)
            c=P2 if e>3 else (P3 if e>1 else P4)
            if y==apex+0:c=P4
            if (x+y)%9==0 and e>3:c=P1
            px[x,y]=c
    L=Image.new('RGBA',(36,36),(0,0,0,0));seal(L,18,18,kind,emb,r=SEALR);A,B=split2(L)
    im.alpha_composite(A,(sx-18-1,apex+2));im.alpha_composite(B,(sx-18+1,apex+3))
    # cards behind the front panel, rising out of the mouth
    for dx,rise in ((-CDX,20),(CDX,15),(0,30)):
        cb=card_back2(*CW)
        for y in range(cb.height):
            for x in range(cb.width):
                X=sx-CW[0]//2+dx+x;Y=ft-rise+y
                if 0<=X<W2 and 0<=Y<im.height:px[X,Y]=cb.getpixel((x,y))
    im.alpha_composite(body.crop((0,top,W2,H)),(0,ft))
    return im
ZIG=[0,1,0,-1,-1,0,1,1,0,-1,0,1,0,-1,0,1,0,-1,0,0,1,0,-1,0,0,1,0,-1,0,1,0,0,-1,0,1,0]
def split2(L):
    A=Image.new('RGBA',L.size,(0,0,0,0));B=A.copy()
    for y in range(L.height):
        k=ZIG[y%len(ZIG)]
        for x in range(L.width):
            p=L.getpixel((x,y))
            if p[3]==0:continue
            (A if x<18+k else B).putpixel((x,y),p)
    return A,B

def clan_emblem_auto(cid,w=16):
    b=Image.open(f'assets/visuals/banners/clan_{cid}.png').convert('RGBA').crop((8,20,56,56))
    out=Image.new('RGBA',b.size,(0,0,0,0))
    for y in range(b.height):
        for x in range(b.width):
            r,g,bb,a=b.getpixel((x,y))
            if a>0 and (r+g+bb)/3>=185:out.putpixel((x,y),(0,0,0,255))
    out=out.crop(out.getbbox());h=max(1,round(out.height*w/out.width));return out.resize((w,h),Image.NEAREST)

COMPACT=["...XXXXXXXXXX...","..XXXXXXXXXXXX..","..XXXXXXXXXXXX..","................","XXXXXXXXXXXXXXXX","XXXXXXXXXXXXXXXX","XXXXXXXXXXXXXXXX","................","..XXXXXXXXXXXX..","..XXXXXXXXXXXX.."]
def clan_emblem(cid,w=16):
    if cid=='compact':
        im=Image.new('RGBA',(16,len(COMPACT)),(0,0,0,0))
        for y,r in enumerate(COMPACT):
            for x,c in enumerate(r):
                if c=='X':im.putpixel((x,y),(0,0,0,255))
        return im
    return clan_emblem_auto(cid,w)

if __name__=='__main__' and sys.argv[1]=='final':
    O='art/handoff/booster-packets/' if W2==56 else 'art/handoff/booster-packets/w46/';os.makedirs(O,exist_ok=True)
    for f in os.listdir(O):
        if f.endswith('.png'):os.remove(O+f)
    kinds=['gear','supplies','purse','gamble'];clans=['compact','crows','dominion','mire','penitents','vigil']
    made={}
    for k in kinds:
        for st in ('closed','cracked','open'):made[f'packet_{k}_{st}']=compose(k,st,emb=emb2(k))
    for c in clans:
        for st in ('closed','cracked','open'):made[f'packet_clan_{c}_{st}']=compose(c,st,tall=16,emb=clan_emblem(c,18),wide=True)
    made['packet_blank_closed']=compose('blank','closed')
    for n,im in made.items():im.save(O+n+'.png');im.resize((im.width*2,im.height*2),Image.NEAREST).save(O+n+'_x2.png')
    ROWH=340
    B=Image.new('RGBA',(8+6*122+8,ROWH*3+20),(26,30,44,255))
    def row(names,y0):
        x=8
        for n in names:
            im=made[n];B.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,y0+ROWH-im.height*2));x+=im.width*2+10
    row([f'packet_{k}_closed' for k in kinds],0);row([f'packet_clan_{c}_closed' for c in clans],ROWH)
    row(['packet_gear_cracked','packet_supplies_open','packet_purse_cracked','packet_clan_vigil_open'],ROWH*2)
    B.convert('RGB').save('docs/art/boards/booster-packets-b.png' if W2==56 else 'docs/art/boards/booster-packets-w46.png')

if __name__=='__main__' and sys.argv[1]=='parts':
    O='art/handoff/booster-packets/parts/';os.makedirs(O,exist_ok=True)
    RAMPS['neutral']=[hx(c) for c in ['341C27','602C2C','752438','A53030','CF573C']]
    for nm,tall in (('loot',0),('clan',16)):
        b=Image.open('art/pixellab-packets/raw/b1.png').convert('RGBA')
        if tall:
            a=b.crop((0,0,b.width,62));m=b.crop((0,62,b.width,62+tall));c=b.crop((0,62,b.width,b.height))
            nb=Image.new('RGBA',(b.width,b.height+tall),(0,0,0,0));nb.alpha_composite(a,(0,0));nb.alpha_composite(m,(0,62));nb.alpha_composite(c,(0,62+tall));b=nb
        b.save(O+f'body_{nm}_closed_no_seal.png')
    L=Image.new('RGBA',(36,36),(0,0,0,0));seal(L,18,18,'neutral',None,r=SEALR)
    bb=L.getbbox();L.crop(bb).save(O+'seal_blank.png')
    A,B=split2(L);A.crop(bb).save(O+'seal_blank_left_half.png');B.crop(bb).save(O+'seal_blank_right_half.png')
    print(bb)
