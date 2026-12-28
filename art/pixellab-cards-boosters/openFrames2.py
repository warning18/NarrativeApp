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
def taut(variant):
    f=canvas(nok); oy=CH-88
    ky=oy+5 if variant==0 else oy+1
    for sx in (13,33): line(f,(sx,oy+12),(23,ky+2),INK,2)
    f[ky-2:ky+4,21:27]=INK; f[ky-1:ky+3,22:26]=BR2; f[ky-1:ky+1,22:24]=np.array([192,148,115,255],np.uint8)
    for k in range(9): put(f,27+k,ky-1-k//3,INK); put(f,26+k,ky-k//3,BR2)
    if variant==1:   # the crimp puffs up under the pull
        for y in range(oy,oy+4):
            for x in (3,4,41,42): pass
        f[oy-1,10:36]=np.where(f[oy,10:36,3:4]>0,f[oy,10:36],f[oy-1,10:36])
    return f
def slack():
    f=canvas(nok); oy=CH-88
    for k in range(24): put(f,17-int(3*np.sin(k*0.45)),oy+13+k,INK); put(f,18-int(3*np.sin(k*0.45)),oy+13+k,BR2)
    for k in range(20): put(f,31+int(3*np.sin(k*0.5+1)),oy+13+k,INK); put(f,32+int(3*np.sin(k*0.5+1)),oy+13+k,BR2)
    f[oy:oy+9,22]=INK; f[oy+1:oy+8,23]=BR   # the crimp loosens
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
    f=canvas(nok); oy=CH-88; f=flaps(f,2,2,oy)
    for y in range(oy,oy+8):
        for x in range(15,31):
            if f[y,x,3]==0: f[y,x]=INK
    return f
def wide():
    oy=CH-88
    body=canvas(nok)
    front=body.copy(); front[:oy+14]=T                 # the front panel only, from the band down
    # the front lip: a curved rim across the opening, light on top
    for x in range(5,41):
        dy=int(2*np.sin((x-5)/36*np.pi)); y=oy+13+dy-3
        front[y,x]=np.array([215,181,148,255],np.uint8); front[y+1,x]=BR2; front[y+2,x]=BR
        front[y-1,x]=INK
    # the folded flaps over the shoulders
    src=body.copy(); fl=flaps(src,6,8,oy)
    for y in range(oy,oy+24):
        for x in list(range(0,12))+list(range(34,46)):
            if fl[y,x,3] and (y<oy+14 or True) and not (front[y,x,3]): front[y,x]=fl[y,x]
    back=np.zeros((CH,46,4),np.uint8)
    for y in range(oy-6,oy+13):
        for x in range(5,41):
            dx=(x-22.5)/18.0; dy=(y-(oy+5))/8.0
            if dx*dx+dy*dy<=1.0: back[y,x]=DK if dy>-0.5 else BR
    for x in range(5,41):
        for y in range(oy-6,oy+13):
            if back[y,x,3] and (y==oy-6 or back[y-1,x,3]==0 or abs(((x-22.5)/18.0)**2+((y-(oy+5))/8.0)**2-1)<0.18): back[y,x]=INK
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
