"""Pack opening for UX-2, by hand (0 gens): 46x100 canvases bottom-aligned with the 46x88 closed pack, the open mouth in two layers (back, front), a card back 52x88. python3 openFrames2.py <kind>"""
import sys,numpy as np
from PIL import Image
kind=sys.argv[1] if len(sys.argv)>1 else 'gear'
P='art/handoff/cards-boosters-samples/packets/B/'
C=np.array(Image.open(P+f'packet_B_{kind}_closed.png').convert('RGBA'))
INK=np.array([9,10,20,255],np.uint8); T=np.array([0,0,0,0],np.uint8); DK=np.array([21,29,40,255],np.uint8); BR=np.array([77,43,50,255],np.uint8); BR2=np.array([122,72,65,255],np.uint8)
CH=100
def canvas(body):
    c=np.zeros((CH,46,4),np.uint8); c[CH-body.shape[0]:]=body; return c
nok=C.copy()
for y in range(8,14): nok[y,19:30]=nok[7,19:30] if y<11 else nok[11,19:30]
for y in range(14,26): nok[y,12:36]=nok[26+(y%3),12:36]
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
            for k in range(3): put(f,x,y+k,INK if k!=1 else BR2)
            put(f,x,y-1,INK)
    # the knot, big, with a highlight, lifted
    f[ky-3:ky+6,20:28]=INK; f[ky-2:ky+5,21:27]=BR2; f[ky-1:ky+3,22:25]=np.array([192,148,115,255],np.uint8); f[ky+3:ky+5,22:26]=BR
    # the two tails pulled up and out to the sides
    for k in range(12): 
        for t in range(3): put(f,28+k,ky-1-k//2+t,INK if t!=1 else BR2)
        for t in range(3): put(f,19-k,ky-1-k//2+t,INK if t!=1 else BR2)
    if variant==1:
        f[oy-1,9:37]=np.where(f[oy,9:37,3:4]>0,f[oy,9:37],f[oy-1,9:37])   # the crimp lifts under the pull
        f[oy-2,13:33]=np.where(f[oy,13:33,3:4]>0,f[oy,13:33],f[oy-2,13:33])
    return f
def slack():
    f=canvas(nok); oy=CH-88
    # the knot gone; two loose ends clearly falling over the pack, 3 px thick, swaying, with frayed tips
    for k in range(38):
        x=16-int(4*np.sin(k*0.28)); y=oy+13+k
        for dx in range(-1,2): put(f,x+dx,y,BR2 if dx==0 else INK)
    for k in range(32):
        x=31+int(4*np.sin(k*0.3+1)); y=oy+13+k
        for dx in range(-1,2): put(f,x+dx,y,BR2 if dx==0 else INK)
    for (x,y) in ((12,oy+51),(13,oy+52),(15,oy+51),(32,oy+45),(34,oy+45),(35,oy+46)): put(f,x,y,INK)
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
        front[y-1,x]=INK; front[y,x]=np.array([215,181,148,255],np.uint8); front[y+1,x]=BR2; front[y+2,x]=BR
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
    Image.fromarray(card_back()).save('art/handoff/pack-opening/card_back_52x88.png')
