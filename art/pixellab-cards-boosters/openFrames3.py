"""Pack opening for UX-2, by hand (0 gens): 46x100 canvases bottom-aligned with the 46x88 closed pack, the open mouth in two layers (back, front), a card back 52x88. python3 openFrames2.py <kind>"""
import sys,numpy as np
from PIL import Image
from scipy import ndimage as ndi
import json
kind=sys.argv[1] if len(sys.argv)>1 else 'gear'
HX=lambda t:np.array([int(t[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
CFG={'gear':dict(src='B/packet_B_gear_closed.png',erase=(10,36,7,27),cord=('090A14','7A4841','C09473')),
'supplies':dict(src='B/packet_B_supplies_closed.png',erase=(6,40,6,35),cord=('4D2B32','D7B594','FFF6E0')),
'purse':dict(src='B/packet_B_purse_closed.png',erase=(6,40,6,38),cord=('411D31','C09473','E7D5B3')),
'gamble':dict(src='B/packet_B_gamble_closed.png',erase=(6,40,6,32),cord=('090A14','A53030','CF573C')),
'gear_better':dict(src='better/packet_B_gear_better_closed.png',erase=(10,36,7,27),cord=('090A14','7A4841','C09473'),seal=True),
'supplies_better':dict(src='better/packet_B_supplies_better_closed.png',erase=(6,40,6,35),cord=('4D2B32','D7B594','FFF6E0'),seal=True,wipe=(19,34,12,42)),
'purse_better':dict(src='better/packet_B_purse_better_closed.png',erase=(6,40,6,38),cord=('411D31','C09473','E7D5B3'),seal=True)}[kind]
P='art/handoff/cards-boosters-samples/packets/'
C=np.array(Image.open(P+CFG['src']).convert('RGBA'))
CINK,CCORE,CHI=[HX(x) for x in CFG['cord']]
INK=np.array([9,10,20,255],np.uint8); T=np.array([0,0,0,0],np.uint8); DK=np.array([21,29,40,255],np.uint8); BR=np.array([77,43,50,255],np.uint8); BR2=np.array([122,72,65,255],np.uint8)
CH=100
def canvas(body):
    c=np.zeros((CH,46,4),np.uint8); c[CH-body.shape[0]:]=body; return c
nok=C.copy()
ex0,ex1,ey0,ey1=CFG['erase']
SEAL=None
if CFG.get('seal'):
    gold=lambda c:(c[0]>150 and c[1]>100 and c[2]<110 and c[0]>c[2]+80)
    m=np.zeros(C.shape[:2],bool)
    for y in range(2,20):
        for x in range(14,33):
            if C[y,x,3] and gold(C[y,x,:3].astype(int)) and (x-23)**2+(y-10)**2<=8**2: m[y,x]=True
    ys,xs=np.where(m); y0,y1,x0,x1=ys.min()-1,ys.max()+2,xs.min()-1,xs.max()+2
    SEAL=C[y0:y1,x0:x1].copy(); SEAL[...,3]=np.where(ndi.binary_dilation(m,iterations=1)[y0:y1,x0:x1],255,0)
    for y in range(y0,y1):
        for x in range(x0,x1):
            if ndi.binary_dilation(m,iterations=1)[y,x]: nok[y,x]=nok[y+ (y1-y0)+1,x] if False else nok[min(87,y+16),x]
# the cord (and the seal) taken off: every pixel in the cord's area whose colour the plain cloth does not use is replaced by the nearest cloth pixel
yy_,xx_=np.mgrid[0:88,0:46]
disc=((xx_-23)**2+((yy_-58)*1.04)**2)<=18**2
cloth_px=(yy_>=44)&~disc&(C[...,3]>0)&(xx_>3)&(xx_<42)
cloth_set={tuple(c) for c in C[cloth_px][:,:3]}
rect=np.zeros((88,46),bool); rect[ey0:ey1,ex0:ex1]=True
LUM=(0.3*C[...,0]+0.59*C[...,1]+0.11*C[...,2]).astype(float); MED=ndi.median_filter(LUM,size=13)
cordm=np.zeros((88,46),bool)
for y in range(ey0,ey1):
    for x in range(ex0,ex1):
        c=tuple(C[y,x,:3])
        if C[y,x,3] and (c not in cloth_set or abs(LUM[y,x]-MED[y,x])>28): cordm[y,x]=True
if SEAL is not None:
    cordm|=ndi.binary_dilation(m,iterations=1)
    # the seal's mount and the slit below it: gold or very dark pixels in the middle column, down to the disc
    for y in range(11,42):
        for x in range(17,30):
            c=C[y,x,:3].astype(int)
            if C[y,x,3] and ((c[0]>150 and c[1]>100 and c[2]<110) or c.sum()<170): cordm[y,x]=True
    rect[11:42,17:30]=True
cordm=ndi.binary_dilation(cordm,iterations=1)&rect
good=~cordm&(C[...,3]>0)&(yy_>=3)
for x in range(ex0,ex1):
    for y in range(max(ey0,11),ey1):
        if cordm[y,x]:
            for d in range(1,40):
                if y+d<88 and good[y+d,x] and not cordm[y+d,x]: nok[y,x]=C[y+d,x]; break
                if y-d>=3 and good[y-d,x] and not cordm[y-d,x] and y-d>=11: nok[y,x]=C[y-d,x]; break
if SEAL is not None:
    # the middle column (the seal's mount and slit) refilled from the cloth beside it, row by row
    for y in range(11,42):
        for x in range(17,30):
            if cordm[y,x]:
                sx=15 if x<23 else 31
                for d in range(0,6):
                    xx=sx-d if x<23 else sx+d
                    if 0<=xx<46 and not cordm[y,xx] and C[y,xx,3]: nok[y,x]=C[y,xx]; break
if CFG.get('wipe'):
    wx0,wx1,wy0,wy1=CFG['wipe']
    for y in range(wy0,wy1):
        for x in range(wx0,wx1):
            xx=wx0-3-((y*3)%3) if x<(wx0+wx1)//2 else wx0-3-((y*5+1)%3)
            nok[y,x]=nok[y,xx]
def put(a,x,y,c):
    if 0<=y<a.shape[0] and 0<=x<a.shape[1]: a[y,x]=c
def line(a,p,q,c,th=1):
    n=max(abs(q[0]-p[0]),abs(q[1]-p[1]),1)
    for i in range(n+1):
        x=round(p[0]+(q[0]-p[0])*i/n); y=round(p[1]+(q[1]-p[1])*i/n)
        for t in range(th): put(a,x,y+t,c)
def rope(a,pts,core=BR2,edge=INK,th=3):
    for (x,y) in pts:
        for dx in range(-th//2-1,th//2+2):
            put(a,x+dx,y,edge)
        for dx in range(-th//2+1,th//2+1):
            put(a,x+dx,y,core)
def taut(variant):
    f=canvas(nok); oy=CH-88
    ky=oy+3 if variant==0 else oy-2
    # two taut cords from the band up to the knot, thick, with a light edge
    for sx in (11,35):
        n=14
        for t in range(n+1):
            x=round(sx+(23-sx)*t/n); y=round(oy+12+(ky+3-(oy+12))*t/n)
            for k in range(3): put(f,x,y+k,CINK if k!=1 else CCORE)
            put(f,x,y-1,INK)
    # the knot, big, with a highlight, lifted
    if SEAL is not None:
        sh,sw=SEAL.shape[:2]; sx=23-sw//2; sy=ky-sh//2
        for yy in range(sh):
            for xx in range(sw):
                if SEAL[yy,xx,3]: put(f,sx+xx,sy+yy,SEAL[yy,xx])
    else:
        f[ky-3:ky+6,20:28]=CINK; f[ky-2:ky+5,21:27]=CCORE; f[ky-1:ky+3,22:25]=CHI; f[ky+3:ky+5,22:26]=BR
    # the two tails pulled up and out to the sides
    for k in range(12): 
        for t in range(3): put(f,28+k,ky-1-k//2+t,CINK if t!=1 else CCORE)
        for t in range(3): put(f,19-k,ky-1-k//2+t,CINK if t!=1 else CCORE)
    if variant==1:
        f[oy-1,9:37]=np.where(f[oy,9:37,3:4]>0,f[oy,9:37],f[oy-1,9:37])   # the crimp lifts under the pull
        f[oy-2,13:33]=np.where(f[oy,13:33,3:4]>0,f[oy,13:33],f[oy-2,13:33])
    return f
def slack():
    f=canvas(nok); oy=CH-88
    # the knot gone; two loose ends clearly falling over the pack, 3 px thick, swaying, with frayed tips
    for k in range(38):
        x=16-int(4*np.sin(k*0.28)); y=oy+13+k
        for dx in range(-1,2): put(f,x+dx,y,CCORE if dx==0 else CINK)
    for k in range(32):
        x=31+int(4*np.sin(k*0.3+1)); y=oy+13+k
        for dx in range(-1,2): put(f,x+dx,y,CCORE if dx==0 else CINK)
    for (x,y) in ((12,oy+51),(13,oy+52),(15,oy+51),(32,oy+45),(34,oy+45),(35,oy+46)): put(f,x,y,CINK)
    if SEAL is not None:
        sh,sw=SEAL.shape[:2]; sx=16-int(4*np.sin(37*0.28))-sw//2; sy=oy+13+38
        for yy in range(sh):
            for xx in range(sw):
                if SEAL[yy,xx,3]: put(f,sx+xx,sy+yy,SEAL[yy,xx])
    # the crimp loosens: a dark seam opens and the scallops lift
    f[oy:oy+10,22]=INK; f[oy:oy+10,23]=np.array([77,43,50,255],np.uint8); f[oy:oy+10,24]=INK
    return f
def flaps(base,spread,drop,y0):
    out=base.copy(); top=base[y0:y0+12].copy(); out[y0:y0+12]=T
    for x in range(46):
        side=-1 if x<23 else 1; dist=abs(x-22.5)/23.0
        dx=int(round(side*spread*(0.3+dist))); dy=int(round(drop*(0.2+dist*1.3)))
        for y in range(12):
            if top[y,x,3]:
                xx=x+dx; yy=y0+y+dy
                if 0<=xx<46 and 0<=yy<out.shape[0]: out[yy,xx]=top[y,x]
    return out
def half():
    f=canvas(nok); oy=CH-88
    top=f[oy:oy+12].copy(); f[oy:oy+12]=T
    LIT=np.array([215,181,148,255],np.uint8)
    for x in range(46):
        side=-1 if x<23 else 1; d=abs(x-22.5)
        gap=max(0,int(round(4.5-d*0.45)))            # the lips part more at the middle
        for y in range(12):
            if top[y,x,3]:
                lift=int(round(max(0,(7-d*0.4)*0.5)))*(1 if y<8 else 0)
                xx=x+side*(2+(1 if d<8 else 0)); yy=oy+y-lift
                if 0<=xx<46 and 0<=yy<CH: f[yy,xx]=top[y,x]
    # the opening between the lips: dark only deep inside, the lip edges lit and inked
    for y in range(oy-2,oy+11):
        for x in range(23-6,23+7):
            if f[y,x,3]==0:
                depth=(y-(oy-2))
                f[y,x]=BR if depth<3 else DK
    for y in range(oy-2,oy+11):
        for x in range(10,37):
            if f[y,x,3] and (f[y,x-1,3]==0 or f[y,x+1,3]==0) and abs(x-22.5)<9: f[y,x]=LIT if x<23 else BR2
    f[oy+10,19:27]=INK
    return f
def wide():
    oy=CH-88
    body=canvas(nok)
    front=body.copy(); front[:oy+12]=T
    crimp=nok[0:11].copy()
    # the crimped top folded outward and down: flipped, hanging over the front of the body
    fold=crimp[::-1]
    for y in range(11):
        for x in range(46):
            if fold[y,x,3]:
                front[oy+12+y,x]=fold[y,x]
    front[oy+11,3:43]=INK                      # the fold line
    front[oy+23,3:43]=np.where(front[oy+23,3:43,3:4]>0,INK,front[oy+23,3:43])
    # the front lip: a lit curve across the opening
    for x in range(4,42):
        dy=int(2*np.sin((x-4)/38*np.pi)); y=oy+9+dy
        front[y-1,x]=INK; front[y,x]=np.array([231,213,179,255],np.uint8); front[y+1,x]=np.array([215,181,148,255],np.uint8); front[y+2,x]=BR2; front[y+3,x]=BR; front[y+4,x]=INK
    # the flaps' tips folded out at the shoulders
    for side,(x0,x1) in enumerate(((1,9),(37,45))):
        for y in range(oy+2,oy+12):
            for x in range(x0,x1):
                src=nok[y-oy-2,x]
                if src[3]: front[y,x]=src
    back=np.zeros((CH,46,4),np.uint8)
    for y in range(oy-6,oy+14):
        for x in range(4,42):
            dx=(x-22.5)/19.0; dy=(y-(oy+4))/9.0
            if dx*dx+dy*dy<=1.0: back[y,x]=DK if dy>-0.55 else BR
    for x in range(4,42):
        for y in range(oy-6,oy+14):
            if back[y,x,3] and (back[y-1,x,3]==0 or abs(((x-22.5)/19.0)**2+((y-(oy+4))/9.0)**2-1)<0.14): back[y,x]=INK
    # the back rim lit
    for x in range(8,38):
        for y in range(oy-6,oy+2):
            if back[y,x,3] and (back[y,x,:3]==BR[:3]).all() and y==min(yy for yy in range(oy-6,oy+14) if back[yy,x,3]): back[y+1,x]=np.array([192,148,115,255],np.uint8)
    return back,front
def slumped():
    oy=CH-88; body=nok[11:]; keep=[y for y in range(body.shape[0]) if y%5!=3]; body=body[keep]
    f=canvas(np.concatenate([nok[:14],body],axis=0)[:])
    f=np.zeros((CH,46,4),np.uint8); full=np.concatenate([nok[:14],body],axis=0); f[CH-full.shape[0]:]=full
    top=CH-full.shape[0]
    # the mouth folded over: a rolled band across the top
    for x in range(5,41):
        f[top+10,x]=INK; f[top+11,x]=np.array([215,181,148,255],np.uint8); f[top+12,x]=BR2; f[top+13,x]=BR; f[top+14,x]=INK
    return f
def card_back():
    w,h=52,88; a=np.zeros((h,w,4),np.uint8)
    L={'k':INK,'d':H('602C2C'),'m':H('884B2B'),'l':H('AD7757'),'h':H('C09473'),'c':H('E7D5B3')} if False else None
    col=lambda s:np.array([int(s[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
    d,m,l,hh,c=col('602C2C'),col('884B2B'),col('AD7757'),col('C09473'),col('E7D5B3')
    a[:]=INK; a[1:-1,1:-1]=d                       # a 1 px darker edge
    a[3:-3,3:-3]=m; a[5:-5,5:-5]=l                 # tooled border bands
    a[7:-7,7:-7]=m
    for x in range(6,w-6,3): a[4,x]=c; a[h-5,x]=c
    for y in range(6,h-6,3): a[y,4]=c; a[y,w-5]=c   # stitches
    a[9:-9,9:-9]=d
    # the emblem: an eight-point rose, light with a dark heart
    cx,cy=w//2,h//2
    for dy in range(-12,13):
        for dx in range(-12,13):
            r=abs(dx)+abs(dy); r2=max(abs(dx),abs(dy))
            if (r<=12 and (abs(dx)<=1 or abs(dy)<=1 or abs(abs(dx)-abs(dy))<=1)) and r<=12: a[cy+dy,cx+dx]=hh
            if r<=5: a[cy+dy,cx+dx]=c
            if r<=2: a[cy+dy,cx+dx]=m
    for (x,y) in ((8,8),(w-9,8),(8,h-9),(w-9,h-9)): a[y-1:y+2,x-1:x+2]=INK; a[y,x]=c
    return a
def H(s): return np.array([int(s[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
if __name__=='__main__':
    import os; D='art/handoff/pack-opening/'+kind+'/'; os.makedirs(D,exist_ok=True)
    back,front=wide()
    fr={'1_closed':canvas(C),'2a_cord_taut_a':taut(0),'2b_cord_taut_b':taut(1),'3_knot_undone':slack(),'4_half_unfolded':half(),'5_open_back':back,'5_open_front':front,'6_slumped':slumped()}
    for f in os.listdir(D): os.remove(D+f) if f.startswith('pack_') else None
    W=Image.new('RGBA',(9*200,100*4+16),(52,60,76,255))
    for i,(k,a) in enumerate(fr.items()):
        Image.fromarray(a).save(D+f'pack_{kind}_{k}.png'); W.alpha_composite(Image.fromarray(a).resize((184,400),Image.NEAREST),(i*200+8,8))
    both=Image.fromarray(back); both.alpha_composite(Image.fromarray(front)); W.alpha_composite(both.resize((184,400),Image.NEAREST),(8*200+8,8))
    W.convert('RGB').save(f'docs/art/boards/pack-opening-{kind}.png')
    pass
