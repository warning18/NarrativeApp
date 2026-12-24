"""Booster packet A (parchment folded like a letter, wax seal), drawn by code in Apollo colours. 0 gens.
python3 art/pixellab-packets/draw.py   -> art/pixellab-packets/out/"""
import os, math, random
from PIL import Image, ImageDraw
def hx(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=hx('090A14');P0=hx('E7D5B3');P1=hx('D7B594');P2=hx('C09473');P3=hx('AD7757');P4=hx('7A4841');P5=hx('4D2B32');WHITE=hx('FFF6E0')
RAMPS={ # darkest .. lightest
 'blank':['3A2A30','5E4A4E','8A7378','AF9A96','D0C0B4'],
 'gear':['172038','253A5E','3C5E8B','4F8FBA','73BED3'],
 'supplies':['19332D','25562E','468232','75A743','A8CA58'],
 'purse':['341C27','602C2C','884B2B','BE772B','DE9E41'],
 'gamble':['241527','411D31','752438','A53030','CF573C'],
 'crows':['241527','402751','7A367B','A23E8C','C65197'],
 'compact':['341C27','602C2C','884B2B','BE772B','DE9E41'],
 'dominion':['172038','253A5E','3C5E8B','4F8FBA','73BED3'],
 'mire':['19332D','25562E','468232','75A743','A8CA58'],
 'penitents':['241527','411D31','752438','A53030','CF573C'],
 'vigil':['151D28','202E37','394A50','577277','819796'],
}
RAMPS={k:[hx(c) for c in v] for k,v in RAMPS.items()}
W=56
def line(px,x0,y0,x1,y1,c,w=1):
    n=max(abs(x1-x0),abs(y1-y0))
    for i in range(n+1):
        t=i/n if n else 0
        x=round(x0+(x1-x0)*t);y=round(y0+(y1-y0)*t)
        for k in range(w):px.putpixel((x+k,y),c) if 0<=x+k<px.width and 0<=y<px.height else None
def disc(im,cx,cy,r,c,ry=None):
    ry=ry or r
    for y in range(int(cy-ry-1),int(cy+ry+2)):
        for x in range(int(cx-r-1),int(cx+r+2)):
            if ((x-cx)/r)**2+((y-cy)/ry)**2<=1:im.putpixel((x,y),c)
def seal(im,cx,cy,kind,emb=None,cracked=False,r=12,seed=3):
    R=RAMPS[kind];rnd=random.Random(seed)
    # wax body with a slightly ragged rim
    pts=[]
    for y in range(cy-r-2,cy+r+3):
        for x in range(cx-r-2,cx+r+3):
            ang=math.atan2(y-cy,x-cx);rr=r+0.45*math.sin(ang*5+seed)+0.35*math.sin(ang*3+1)
            d=math.hypot(x-cx,y-cy)
            if d<=rr:pts.append((x,y,d,rr))
    for x,y,d,rr in pts:
        c=R[2]
        if d>rr-1.2:c=R[0]            # outline
        elif d>rr-2.4:c=R[1]          # dark rim (shade on lower right)
        im.putpixel((x,y),c)
    # lit rim top-left
    for x,y,d,rr in pts:
        if rr-3.6<d<=rr-2.4 and (x-cx)+(y-cy)<-3:im.putpixel((x,y),R[3])
    # stamped ring
    for x,y,d,rr in pts:
        if 7.6<=d<8.6:im.putpixel((x,y),R[1] if (x-cx)+(y-cy)>=0 else R[3])
    # emblem stamped: dark body (black pixels), lit parts (white pixels), a lit edge offset down-right
    if emb is not None:
        ew,eh=emb.size;ox,oy=cx-ew//2,cy-eh//2
        for y in range(eh):
            for x in range(ew):
                p=emb.getpixel((x,y))
                if p[3]>0 and p[:3]==(0,0,0):im.putpixel((ox+x+1,oy+y+1),R[3])
        for y in range(eh):
            for x in range(ew):
                p=emb.getpixel((x,y))
                if p[3]>0:im.putpixel((ox+x,oy+y),R[0] if p[:3]==(0,0,0) else R[4])
    if cracked:  # a jagged crack through the seal, halves drawn apart by the caller
        pass
def card_edges(im,x0,x1,y,n=3):
    for i in range(n):
        yy=y+i*2;dx=(i-1)
        for x in range(x0+dx,x1+dx+1):
            im.putpixel((x,yy),P4 if i==0 else P5);im.putpixel((x,yy+1),WHITE)
        im.putpixel((x0+dx-1,yy+1),P5);im.putpixel((x1+dx+1,yy+1),P5)
def packet(kind='blank',emb=None,H=100,state='closed',tall=0,cracked=False,flap=True,with_seal=True,notch=False):
    H=H+tall
    top=9
    im=Image.new('RGBA',(W,H),(0,0,0,0))
    card_edges(im,8,W-9,1)
    # body
    for y in range(top,H-1):
        for x in range(1,W-1):
            c=P0
            if x<=3:c=P1
            if x>=W-5:c=P2
            if x>=W-3:c=P3
            if y>=H-6:c=P2 if x<W-3 else P3
            im.putpixel((x,y),c)
    for x in range(1,W-1):im.putpixel((x,top),P5);im.putpixel((x,H-2),P5)
    for y in range(top,H-1):im.putpixel((1,y),P5);im.putpixel((W-2,y),P5)
    for cx_,cy_ in ((1,top),(W-2,top),(1,H-2),(W-2,H-2)):im.putpixel((cx_,cy_),(0,0,0,0))
    sx,sy=W//2,top+30
    # flap: triangle from the top corners down to just below the seal
    for y in (range(top+1,sy+6) if flap else []):
        t=(y-top)/(sy+6-top);half=int((W-4)/2*(1-t))
        for x in range(sx-half,sx+half+1):
            im.putpixel((x,y),P1 if x<sx+half-2 else P2)
    if flap:
        line(im,2,top+1,sx,sy+6,P4);line(im,W-3,top+1,sx,sy+6,P4)
        line(im,3,top+1,sx-1,sy+5,P3);line(im,W-4,top+1,sx+1,sy+5,P3)
    if notch:
        for y in range(top+1,sy+6):
            t=(y-top)/(sy+6-top);half=int((W-4)/2*(1-t))
            for x in range(sx-half,sx+half+1):im.putpixel((x,y),INK if (y<top+3 or x<sx-half+2 or x>sx+half-2) else P5)
        line(im,2,top+1,sx,sy+6,P4);line(im,W-3,top+1,sx,sy+6,P4)
    # lower folds: faint lines from the bottom corners toward the seal
    line(im,3,H-3,sx-3,sy+14,P2);line(im,W-4,H-3,sx+3,sy+14,P2)
    line(im,4,H-3,sx-3,sy+15,P1);line(im,W-5,H-3,sx+3,sy+15,P1)
    rnd=random.Random(5)
    for _ in range(14):
        x=rnd.randrange(5,W-6);y=rnd.randrange(sy+16,H-7);im.putpixel((x,y),P1 if rnd.random()<.6 else P2)
    if with_seal:seal(im,sx,sy,kind,emb,r=13)
    return im,(sx,sy)
# ---------------- emblems (one-colour silhouettes, drawn by hand in pixels) ----------------
EM={
'gear':["XXXXXXXXXXXX..",".XXXXXXXXXXXXX","...XXXXXXXXXX.",".....XXXXX....",".....XXXXX....","....XXXXXXX...","...XXXXXXXXX.."],
'supplies':["...XXXX...","...XXXX....","....XX....","...XXXX...","..XXXXXX..",".XXXXXXXX.",".XXXXXXXX.",".XXXXXXXX.","..XXXXXX.."],
'purse':["..XX..XX..","...XXXX...","...XXXX...","..XXXXXX..",".XXXXXXXX.","XXXXXXXXXX","XXXXXXXXXX","XXXXXXXXXX",".XXXXXXXX."],
'gamble':["..XXXXXXXX..",".XXXXXXXXXX.","XXX......XXX","XXX......XXX",".........XXX","........XXX.","......XXXX..",".....XXX....",".....XXX....",".....XXX....","............",".....XXX....",".....XXX...."],
}
def emblem(kind):
    rows=EM[kind];im=Image.new('RGBA',(len(rows[0]),len(rows)),(0,0,0,0))
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c=='X':im.putpixel((x,y),(0,0,0,255))
    return im
def clan_emblem(cid,w=14):
    b=Image.open(f'assets/visuals/banners/clan_{cid}.png').convert('RGBA')
    bb=b.getbbox();b=b.crop(bb);cw,ch=b.size
    c=b.crop((cw//4,ch//5,cw-cw//4,ch*3//5))  # the emblem region of the banner
    g=c.convert('L');lo=sorted(g.getdata())[len(g.getdata())//3]
    out=Image.new('RGBA',c.size,(0,0,0,0))
    for y in range(c.height):
        for x in range(c.width):
            if c.getpixel((x,y))[3]>0 and g.getpixel((x,y))>=170:out.putpixel((x,y),(0,0,0,255))
    out=out.crop(out.getbbox()) if out.getbbox() else out
    h=max(1,round(out.height*w/out.width));return out.resize((w,h),Image.NEAREST)

def clan_emblem(cid,w=16):
    b=Image.open(f'assets/visuals/banners/clan_{cid}.png').convert('RGBA').crop((8,20,56,56))
    out=Image.new('RGBA',b.size,(0,0,0,0))
    for y in range(b.height):
        for x in range(b.width):
            r,g,bb,a=b.getpixel((x,y))
            if a>0 and (r+g+bb)/3>=185:out.putpixel((x,y),(0,0,0,255))
    out=out.crop(out.getbbox());h=max(1,round(out.height*w/out.width));return out.resize((w,h),Image.NEAREST)
def card_back(w=20,h=30,kind='blank'):
    c=Image.new('RGBA',(w,h),INK)
    for x in range(w):c.putpixel((x,0),P5);c.putpixel((x,h-1),P5)
    for y in range(h):c.putpixel((0,y),P5);c.putpixel((w-1,y),P5)
    for x in range(2,w-2):c.putpixel((x,2),P3);c.putpixel((x,h-3),P3)
    for y in range(2,h-2):c.putpixel((2,y),P3);c.putpixel((w-3,y),P3)
    cx,cy=w//2,h//2
    for y in range(h):
        for x in range(w):
            d=abs(x-cx)+abs(y-cy)
            if d in (7,8):c.putpixel((x,y),P2)
            elif d<=2:c.putpixel((x,y),RAMPS[kind][3] if kind!='blank' else P3)
    return c
def seal_layer(kind,emb,r=13):
    L=Image.new('RGBA',(34,34),(0,0,0,0));seal(L,17,17,kind,emb,r=r);return L
def split(L,gap=2):
    zig=[0,1,0,-1,-1,0,1,1,0,-1,0,1,0,-1,0,1,0,-1,0,0,1,0,-1,0,0,1,0,-1,0,1,0,0,-1,0]
    A=Image.new('RGBA',L.size,(0,0,0,0));B=A.copy()
    for y in range(L.height):
        k=zig[y%len(zig)]
        for x in range(L.width):
            p=L.getpixel((x,y))
            if p[3]==0:continue
            (A if x<17+k else B).putpixel((x,y),p)
    return A,B
def render(kind,state='closed',tall=0,emb=None):
    if state=='closed':return packet(kind,emb,tall=tall)[0]
    base,(sx,sy)=packet(kind,emb,tall=tall,with_seal=False)
    L=seal_layer(kind,emb)
    if state=='cracked':
        A,B=split(L)
        zig=[0,1,0,-1,-1,0,1,1,0,-1,0,1,0,-1,0,1,0,-1,0,0,1,0,-1,0,0,1,0,-1,0,1,0,0,-1,0]
        for yy in range(34):
            base.putpixel((sx-17+17+zig[yy%len(zig)],sy-17+yy),INK) if L.getpixel((17+zig[yy%len(zig)],yy))[3]>0 else None
        base.alpha_composite(A,(sx-17-1,sy-17));base.alpha_composite(B,(sx-17+1,sy-17+1))
        return base
    # open
    EXTRA=60
    top=9
    body,_=packet(kind,emb,tall=tall,flap=False,with_seal=False,notch=True)
    H=body.height
    im=Image.new('RGBA',(W,H+EXTRA),(0,0,0,0))
    # flap folded back above the packet: underside showing, apex up
    ft=top+EXTRA
    px=im.load();apex=4
    for y in range(apex,ft):
        t=(y-apex)/(ft-apex);half=int((W-4)/2*t)
        for x in range(W//2-half,W//2+half+1):
            c=P2 if abs(x-W//2)<half-1 else P4
            if y==apex or abs(x-W//2)>=half-1:c=P4
            elif abs(x-W//2)>=half-3:c=P3
            px[x,y]=c
    # seal halves on the folded flap, near its tip
    A,B=split(L)
    im.alpha_composite(A,(W//2-17-2,apex+1));im.alpha_composite(B,(W//2-17+2,apex+3))
    # front panel, then the cards standing in the opening (drawn only over the opening and the air above)
    im.alpha_composite(body.crop((0,9,W,H)),(0,ft))
    px=im.load()
    for dx,rise in ((-14,16),(14,12),(0,30)):
        cb=card_back(22,34,kind)
        for y in range(cb.height):
            for x in range(cb.width):
                X=W//2-11+dx+x;Y=ft-rise+y
                if 0<=X<W and 0<=Y<im.height and (px[X,Y][3]==0 or px[X,Y] in (INK,P5) or (Y<ft and px[X,Y] in (P2,P3,P4))):px[X,Y]=cb.getpixel((x,y))
    return im
if __name__=='__main__':
    O='art/handoff/booster-packets/';os.makedirs(O,exist_ok=True)
    kinds=['gear','supplies','purse','gamble'];clans=['compact','crows','dominion','mire','penitents','vigil']
    made={}
    for k in kinds:
        for st in ('closed','cracked','open'):made[f'packet_{k}_{st}']=render(k,st,emb=emblem(k))
    for c in clans:
        for st in ('closed','cracked','open'):made[f'packet_clan_{c}_{st}']=render(c,st,tall=16,emb=clan_emblem(c))
    made['packet_blank_closed']=render('blank','closed')
    for n,im in made.items():im.save(O+n+'.png');im.resize((im.width*2,im.height*2),Image.NEAREST).save(O+n+'_x2.png')
    # board: row 1 closed kinds, row 2 clans, row 3 the three states of gear
    def row(names,y0):
        x=8
        for n in names:
            im=made[n];B.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(x,y0+ROWH-im.height*2));x+=im.width*2+10
    ROWH=340
    B=Image.new('RGBA',(8+6*122+8,ROWH*3+20),(26,30,44,255))
    row([f'packet_{k}_closed' for k in kinds],0)
    row([f'packet_clan_{c}_closed' for c in clans],ROWH)
    row(['packet_gear_closed','packet_gear_cracked','packet_gear_open','packet_gamble_cracked','packet_clan_vigil_open'],ROWH*2)
    B.convert('RGB').save('docs/art/boards/booster-packets-a.png');print(B.size)
