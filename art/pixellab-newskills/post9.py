"""Ink stroke v3 by hand: one stroke of a Japanese brush, 120x44, rising ~15 degrees to the right: a lighter start that swells, hair streaks (more toward the end), a dry split end, thrown splashes, black with a soft broken cream edge."""
import numpy as np, os, math
from PIL import Image
from scipy import ndimage as ndi
O='art/handoff/new-skills/'
W,H=120,44
def hsh(a,b,c=0): return (((int(a)*73856093)^(int(b)*19349663)^(int(c)*83492791))%1000003)/1000003.0
BLK=(13,17,26);LG1=(32,46,55);LG2=(57,74,80)
a=np.zeros((H,W,4),np.uint8)
# centre line: from (6,36) rising to (108,10): about 14.4 degrees, a very slight bow
P0=(6.0,36.0); P1=(108.0,9.0)
def centre(t):
    x=P0[0]+(P1[0]-P0[0])*t; y=P0[1]+(P1[1]-P0[1])*t+2.0*math.sin(t*math.pi)   # bows down a little in the middle
    return x,y
def width(t):
    if t<0.08: return 3.0+t/0.08*4.0                         # a pointed landing
    if t<0.38: return 7.0+(t-0.08)/0.30*9.0                    # swells
    if t<0.72: return 16.0-(t-0.38)/0.34*3.5
    return 12.5-(t-0.72)/0.28*4.5                             # dries out toward the end
N=2200
for i in range(N):
    t=i/float(N-1); cx,cy=centre(t); cx2,cy2=centre(min(1,t+0.002)); dx,dy=cx2-cx,cy2-cy; L=math.hypot(dx,dy) or 1; nx,ny=-dy/L,dx/L
    w=width(t); half=w/2.0
    v=-half
    while v<=half:
        # bristle id by offset; gaps (hair streaks) appear along runs, more and more toward the end
        b=int(math.floor((v+half)*1.0)); run=int(t*102/26.0+hsh(b,7)*3)
        p=0.06+0.60*(t**1.5)
        if t>0.78: p+=0.25
        gap=hsh(b,run,3)<p*(0.35+0.9*abs(v)/max(half,1))
        # the dry split end: three or four bristle groups part from each other
        if t>0.86:
            g=int((v+half)/max(1.0,w)*4)
            if hsh(g,5)<0.6 and ((v+half)*3)%3.0<1.3: gap=True
            if t>0.86+hsh(g,9)*0.14: gap=True              # each group ends at its own place
        if not gap:
            x=int(round(cx+nx*v)); y=int(round(cy+ny*v))
            if 0<=x<W and 0<=y<H:
                col=BLK
                if t<0.22: col=LG2 if t<0.08 else (LG1 if t<0.16 else BLK)      # a lighter start
                if abs(v)>half*0.8 and t<0.5 and hsh(x,y,2)<0.15: col=LG1           # soft wet edge
                a[y,x]=col+(255,)
        v+=0.5
# wet sheen on the thick part
for t in np.linspace(0.30,0.6,16):
    cx,cy=centre(t); xx=int(round(cx)); yy=int(round(cy))-3
    if 0<=xx<W and 0<=yy<H and a[yy,xx,3]: a[yy,xx]=LG2+(255,)
# close small holes inside the body, remove specks under 3 px, then the splashes
al=a[...,3]>0; lab,n=ndi.label(al,structure=np.ones((3,3)))
for i,sz in enumerate(ndi.sum(al,lab,range(1,n+1))):
    if sz<3: a[lab==i+1]=0
hole=~(a[...,3]>0); hl,hn=ndi.label(hole)
for i,sz in enumerate(ndi.sum(hole,hl,range(1,hn+1))):
    if sz<=2:
        ys,xs=np.nonzero(hl==i+1)
        if not (xs.min()==0 or ys.min()==0 or xs.max()==W-1 or ys.max()==H-1): a[hl==i+1]=BLK+(255,)
splash=[(114,5,2),(118,14,1),(110,2,1),(104,6,1),(116,22,2),(2,30,1),(10,41,1),(98,2,1),(84,3,1),(119,9,1)]
for (x,y,s) in splash:
    if 0<=x<W and 0<=y<H:
        for dy in range(s):
            for dx in range(s): 
                if x+dx<W and y+dy<H: a[y+dy,x+dx]=BLK+(255,)
# soft broken cream edge, two paper tones, gaps
al=a[...,3]>0; ring=ndi.binary_dilation(al,structure=ndi.generate_binary_structure(2,1))&~al
for y,x in zip(*np.nonzero(ring)):
    h=((x*73856093)^(y*19349663))%100
    if h<18: continue
    a[y,x]=((184,172,146,255) if h<62 else (206,196,170,255))
os.makedirs(O+'ink_of_death',exist_ok=True)
Image.fromarray(a).save(O+'ink_of_death/ink_stroke.png')
for nm,bg in (('d',(24,22,32,255)),('c',(255,246,224,255))):
    S=5; im=Image.fromarray(a).resize((W*S,H*S),Image.NEAREST); out=Image.new('RGBA',im.size,bg); out.alpha_composite(im); out.convert('RGB').save(f'/tmp/ink_{nm}.png')
print('ok')
