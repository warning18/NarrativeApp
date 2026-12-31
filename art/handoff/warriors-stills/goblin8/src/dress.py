import numpy as np
from PIL import Image
from collections import deque
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
R='/tmp/np/docs/feedback/goblin-ref/'
B1=H('4D2B32');B2=H('7A4841');B3=H('AD7757');B4=H('C09473');RIM=H('DE9E41');RIMD=H('BE772B');LENS=H('73BED3');LENSD=H('4F8FBA');STR=H('4D2B32')
def isink(p): return p[3]==0 or (int(p[0])+int(p[1])+int(p[2]))<60
# per view: seed, x-window, neck centre (None=back), patch
V={'south':dict(seed=(30,34),win=(23,37),neck=30),
   'south-east':dict(seed=(31,34),win=(24,38),neck=33),
   'east':dict(seed=(30,34),win=(22,38),neck=None,side=True,armcut=(28,37)),
   'north-east':dict(seed=(30,34),win=(22,38),neck=None),
   'north':dict(seed=(30,34),win=(22,39),neck=None),
   'north-west':dict(seed=(30,34),win=(23,40),neck=None),
   'west':dict(seed=(36,34),win=(24,40),neck=None,side=True,armcut=(24,33)),
   'south-west':dict(seed=(31,34),win=(24,38),neck=29)}
def lens(px,x0,x1,y0,y1):
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            corner=(x in(x0,x1)) and (y in(y0,y1))
            if corner: continue
            edge= y in(y0,y1) or x in(x0,x1)
            px[x,y]=(RIM if edge else LENS)+(255,)
    if x1-x0>=3 and y1-y0>=3:
        px[x0+1,y0+1]=LENSD+(255,); 
        if x1-x0>=4: px[x0+2,y0+1]=LENSD+(255,)
        px[x1,y1-1]=RIMD+(255,);px[x0+1,y1]=RIMD+(255,)
def strap(px,xa,xb,y,over_hair=True):
    for x in range(xa,xb+1):
        if px[x,y][3] and not isink(px[x,y]) or True:
            px[x,y]=STR+(255,)
        if px[x,y+1][3] and not isink(px[x,y+1]): px[x,y+1]=B2+(255,)
GOG={ # (strap xa,xb,y), lenses list (x0,x1,y0,y1)
 'south':((23,37,15),[(24,28,13,17),(32,36,13,17)]),
 'south-east':((24,40,15),[(27,31,13,17),(35,38,13,17)]),
 'east':((22,30,14),[(31,36,12,16)]),
 'north-east':((23,39,15),[(39,40,14,16)]),
 'north':((21,40,15),[]),
 'north-west':((23,40,15),[(23,24,14,16)]),
 'west':((28,40,14),[(24,29,12,16)]),
 'south-west':((22,38,15),[(21,24,13,17),(27,31,13,17)]),
}
def dress(name):
    im=Image.open(R+name+'.png').convert('RGBA'); px=im.load(); W,Hh=im.size
    v=V[name]; sx,sy=v['seed']; xa,xb=v['win']
    reg=set(); q=deque([(sx,sy)])
    while q:
        x,y=q.popleft()
        if (x,y) in reg or not(xa<=x<=xb) or not(30<=y<=38): continue
        if isink(px[x,y]): continue
        reg.add((x,y)); q.extend([(x+1,y),(x-1,y),(x,y+1),(x,y-1)])
    ac=v.get('armcut')
    if ac:
        reg={(x,y) for (x,y) in reg if not(ac[0]<=x<=ac[1] and y>=32)}
        for x in range(ac[0],ac[1]+1):
            if not isink(px[x,32]) or True: px[x,32]=H('090A14')+(255,)
    # neck opening
    ncx=v.get('neck')
    if ncx:
        half={30:3,31:3,32:2,33:1,34:1}
        reg={(x,y) for (x,y) in reg if not(y in half and abs(x-ncx)<=half[y])}
    xs=[x for x,y in reg]; cx=int(np.mean(xs)); minx,maxx=min(xs),max(xs)
    for (x,y) in reg:
        c=B2
        if (x-1,y) not in reg or y==30 and False: c=B3 if (y%2==0) else B2
        if (x+1,y) not in reg or (x,y+1) not in reg: c=B1
        px[x,y]=c+(255,)
    # patch
    pxl=cx+2 if not v.get('side') else cx
    for y in range(32,36):
        for x in range(pxl,pxl+4):
            if (x,y) in reg and (x+1,y) in reg and (x,y+1) in reg: px[x,y]=B3+(255,)
    for x in range(pxl,pxl+4):
        if (x,32) in reg: px[x,32]=B4+(255,)
    # stitches at hem
    for x in range(minx+1,maxx,3):
        if (x,37) in reg: px[x,37]=B3+(255,)
    # goggles
    (sa,sb,syy),lenses=GOG[name]
    strap(px,sa,sb,syy)
    for L in lenses: lens(px,*L)
    return im
if __name__=='__main__':
    dirs=['south','south-east','east','north-east','north','north-west','west','south-west']
    S=6;W=34*S
    sheet=Image.new('RGB',(W*4,2*(50*S)+10),(48,46,60))
    for i,n in enumerate(dirs):
        im=dress(n); im.save(f'/tmp/g8/{n}_64.png')
        b=Image.new('RGBA',im.size,(48,46,60,255)); b.alpha_composite(im)
        sheet.paste(b.convert('RGB').crop((14,6,48,56)).resize((W,50*S),Image.NEAREST),((i%4)*W,(i//4)*(50*S+5)))
    sheet.save('/tmp/g8/sheet64.png')
