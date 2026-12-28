"""Embellishment styles by hand on a plain vellum page, 216x400: wave (Hokusai), tonga (bark cloth), india (block print), common and legendary. ink = PixelLab (genH.py). python3 cardK.py"""
import sys,math; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
INK=H('090A14'); W_,H_=216,400
def page():
    a=np.zeros((H_,W_,4),np.uint8); a[:]=H('090A14'); a[2:-2,2:-2]=H('E7D5B3'); a[5:-5,5:-5]=H('FFF6E0')
    a[0:3,0:3]=0;a[0:3,-3:]=0;a[-3:,0:3]=0;a[-3:,-3:]=0; return a
def put(a,x,y,c):
    if 0<=x<a.shape[1] and 0<=y<a.shape[0]: a[y,x]=c
def line(a,p,q,c,th=1):
    n=int(max(abs(q[0]-p[0]),abs(q[1]-p[1]),1))
    for i in range(n+1):
        x=round(p[0]+(q[0]-p[0])*i/n); y=round(p[1]+(q[1]-p[1])*i/n)
        for dx in range(th):
            for dy in range(th): put(a,x+dx,y+dy,c)
def rect(a,x0,y0,x1,y1,c): a[y0:y1,x0:x1]=c
def curve(a,pts,c,th=2):
    for i in range(len(pts)-1): line(a,pts[i],pts[i+1],c,th)
def drop(a,cx,cy,c,s=1):
    # an ink drop: a point on top, a round belly
    rows=[(0,0),(1,1),(2,1),(3,2),(4,2),(5,3),(6,3),(7,4),(8,4),(9,4),(10,3),(11,2)]
    for j,(y,hw) in enumerate(rows):
        for x in range(-hw,hw+1): put(a,cx+x,cy+y,c)
def knot(a,cx,cy,c,th=2,gold=False,wid=44,hei=22):
    pts=[]
    for k in range(0,361,6):
        t=math.radians(k); pts.append((cx+wid/2*math.sin(t),cy+hei/2*math.sin(2*t)))
    curve(a,[(round(x),round(y)) for x,y in pts],c,th)
    if gold: curve(a,[(round(x)+0,round(y)+0) for x,y in pts[::1]],H('F2C14E'),1)
    # the cut end, loose: a short tail falling from the right loop with a frayed tip
    x0,y0=round(cx+wid/2*math.sin(math.radians(60))),round(cy+hei/2*math.sin(math.radians(120)))
    curve(a,[(x0,y0),(x0+4,y0+8),(x0+3,y0+15),(x0+6,y0+20)],c,th)
    for dx in (-2,0,2): line(a,(x0+6,y0+20),(x0+6+dx,y0+25),c,1)
def border(a,x0,y0,x1,y1,fn):
    fn(a,x0,y0,x1,y1)
# ---------------- wave (Hokusai) ----------------
B1,B2,B3,B4=H('202E37'),H('3C5E8B'),H('4F8FBA'),H('73BED3')
def wave_band(a,x0,y0,x1,y1,horiz=True):
    # a row of wave crests with a curling tip, flat tones, a clear outline
    if horiz:
        for x in range(x0,x1):
            ph=(x-x0)%16
            hgt=int(5*math.sin(ph/16*math.pi))
            for y in range(y0,y1):
                if (y1-1-y)<=hgt+2: put(a,x,y,B2 if (y1-1-y)>1 else B3)
            put(a,x,y1-1-hgt-2,INK)
            if ph in (12,13,14): put(a,x,y1-hgt-5,B4)
    else:
        for y in range(y0,y1):
            ph=(y-y0)%16; hgt=int(5*math.sin(ph/16*math.pi))
            for x in range(x0,x1):
                if (x-x0)<=hgt+1: put(a,x,y,B2 if (x-x0)>1 else B3)
            put(a,x0+hgt+2,y,INK)
def wave_card(tier):
    a=page()
    if tier=='common':
        wave_band(a,8,376,208,392); rect(a,8,373,208,375,INK)
        for x in range(8,208): a[373,x]=B1
        # a tiny wave crest shaped like a drop, high on the page's top edge
        drop(a,108,16,B2)
    else:
        wave_band(a,8,372,208,392); wave_band(a,8,8,208,28)
        for k in range(2): wave_band(a,8,0,22,1)
        wave_band(a,8,30,26,372,horiz=False); wave_band(a,208,30,190,372,horiz=False) if False else None
        for y in range(30,372):
            ph=(y-30)%16; hgt=int(5*math.sin(ph/16*math.pi))
            for x in range(190,208):
                if (207-x)<=hgt+1: put(a,x,y,B2 if (207-x)>1 else B3)
            put(a,207-hgt-2,y,INK)
        knot(a,108,44,B2,th=3,gold=True,wid=50,hei=20)
    return a
# ---------------- tonga (bark cloth) ----------------
T1,T2,T3=H('4D2B32'),H('7A4841'),H('AD7757')
def tonga_band(a,x0,y0,x1,y1,horiz=True,wide=10):
    # alternating triangles, brown on black, between two plain lines
    if horiz:
        rect(a,x0,y0,x1,y1,T1)
        for x in range(x0,x1):
            ph=(x-x0)%wide
            for y in range(y0+2,y1-2):
                d=(y-(y0+2))
                if abs(ph-wide//2)<=(y1-y0-4-d)//2: put(a,x,y,T3 if d%3 else T2)
        a[y0,x0:x1]=INK; a[y1-1,x0:x1]=INK
    else:
        rect(a,x0,y0,x1,y1,T1)
        for y in range(y0,y1):
            ph=(y-y0)%wide
            for x in range(x0+2,x1-2):
                d=(x-(x0+2))
                if abs(ph-wide//2)<=(x1-x0-4-d)//2: put(a,x,y,T3 if d%3 else T2)
        a[y0:y1,x0]=INK; a[y0:y1,x1-1]=INK
def tonga_card(tier):
    a=page()
    if tier=='common':
        tonga_band(a,8,8,208,18); 
        for x in range(30,190,20): drop(a,x,22,T1)      # a row of tiny drops under the band
        tonga_band(a,8,382,208,392)
    else:
        for (x0,y0,x1,y1,h) in ((8,8,208,24,True),(8,376,208,392,True)): tonga_band(a,x0,y0,x1,y1,h,wide=12)
        tonga_band(a,8,24,22,376,False,wide=12); tonga_band(a,194,24,208,376,False,wide=12)
        # a braid in the top band: two strands crossing, one gold thread in a single band
        for x in range(30,190):
            y=16+int(3*math.sin(x/5)); put(a,x,y,T2); put(a,x,y+1,INK)
            y2=16-int(3*math.sin(x/5)); put(a,x,y2,T3); put(a,x,y2+1,INK)
        a[26,8:208]=H('F2C14E')
        knot(a,108,44,T1,th=3,wid=50,hei=20)
    return a
# ---------------- india (block print) ----------------
I1,I2,I3,I4=H('202E37'),H('3C5E8B'),H('A53030'),H('E7D5B3')
def india_border(a,t):
    # a stepped border in indigo and madder red
    step=6
    for k in range(t):
        for (x0,y0,x1,y1) in ((8+k*0,8+k*0,208,8+(k+1)),):
            pass
    for side in range(4):
        pass
def india_card(tier):
    a=page(); t=2 if tier=='common' else 4
    # stepped border: each level in from the edge, alternating indigo and madder
    for lv in range(t):
        o=8+lv*6; c=I2 if lv%2==0 else I3
        for x in range(o,W_-o):
            # a step every 12 px
            s=3*(((x-o)//12)%2); 
            put(a,x,o+s,c); put(a,x,o+s+1,c); put(a,x,H_-o-1-s,c); put(a,x,H_-o-2-s,c)
        for y in range(o,H_-o):
            s=3*(((y-o)//12)%2)
            put(a,o+s,y,c); put(a,o+s+1,y,c); put(a,W_-o-1-s,y,c); put(a,W_-o-2-s,y,c)
    a_=a
    cx=108
    if tier=='common':
        drop(a,cx,36,I1)
        for k in range(8):
            ang=k*math.pi/4; put(a,round(cx+9*math.cos(ang)),round(41+9*math.sin(ang)),I3)    # a ring of dots round the drop
    else:
        knot(a,cx,46,I2,th=2,wid=46,hei=20,gold=True)
        for gx in range(cx-30,cx+31,10):
            for gy in (28,64): put(a,gx,gy,I3); put(a,gx+1,gy,I3)
        for k in range(10,H_-10,20):    # a sun, a leaf: a small rhythm down the sides
            a[k:k+3,13:16]=I3
    return a
if __name__=='__main__':
    import os; O='art/handoff/card-embellishments/'; os.makedirs(O,exist_ok=True)
    cards={('wave','common'):wave_card('common'),('wave','legendary'):wave_card('legendary'),('tonga','common'):tonga_card('common'),('tonga','legendary'):tonga_card('legendary'),('india','common'):india_card('common'),('india','legendary'):india_card('legendary')}
    for (s,t),a in cards.items(): Image.fromarray(a).save(O+f'card_{s}_{t}_216x400.png')
    B=Image.new('RGBA',(6*230,414),(52,60,76,255))
    for i,(k,a) in enumerate(cards.items()): B.alpha_composite(Image.fromarray(a),(i*230+6,6))
    B.convert('RGB').save('/tmp/ck.png')
