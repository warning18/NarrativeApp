"""Descent stair with 24 lamps (Maps' brief): the existing root stair, lamps drawn by code like the gardener's hanging lamp. 0 gens.
python3 descent.py -> descent_lamps_lit.png, descent_lamps_dark.png"""
import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); N1=H('151D28'); N2=H('202E37'); G1=H('394A50'); G2=H('577277'); G3=H('819796')
Y0=H('DE9E41'); Y1=H('E8C170'); Y2=H('F2C14E'); CR=H('FFF6E0'); O1=H('DA863E'); R1=H('CF573C'); BR=H('7A4841')
SRC='assets/visuals/descent/descent_rootstair.png'
# lamp centres (hook point) along the stair from depth 1 (top) to 24 (bottom): Maps' guide, estimated from brief-descent-layout.png
PTS=[(104,56),(112,66),(121,76),(127,88),(129,100),(121,112),(112,122),(105,131),(94,141),(84,151),(75,162),(67,171),(55,180),(48,191),(51,202),(59,212),(70,222),(81,230),(92,237),(101,246),(116,252),(126,260),(138,267),(150,276)]
BIG={6,12,18,24}
def lamp(big,lit):
    w,h=(10,14) if big else (8,12)
    s=np.zeros((h,w,4),np.uint8); cx=w//2
    s[0,cx-1:cx+1]=G2                                   # the hook
    s[1,cx-1]=G2; s[1,cx]=INK
    top=2
    s[top,1:w-1]=INK; s[top+1,2:w-2]=G2; s[top+1,1]=INK; s[top+1,w-2]=INK       # the cap
    for y in range(top+2,h-2):                                                  # the cage
        s[y,0]=INK; s[y,w-1]=INK; s[y,1]=G1; s[y,w-2]=N2
        for x in range(2,w-2):
            t=(y-(top+2))/max(1,(h-2-(top+2)-1))
            if lit:
                d=abs(x-(w-1)/2)/((w-4)/2+0.01)
                v=(1-d*0.9)*(0.6+0.5*(1-abs(t-0.55)*1.6))
                s[y,x]=CR if v>0.95 else Y2 if v>0.78 else Y1 if v>0.6 else Y0 if v>0.45 else O1
            else: s[y,x]=G1 if (x==2 and y==top+2) else (H('202E37') if (x+y)%2 else N1)
    if not lit:
        s[top+2:h-2,w//2]=G1                                  # a bar of the cage
        s[top+3,2]=G3; s[top+4,2]=G2                        # a glint on the glass
        s[0,cx-1:cx+1]=G3; s[1,cx-1]=G3                     # a lighter hook
    s[h-2,1:w-1]=G1 if not lit else G2; s[h-2,0]=INK; s[h-2,w-1]=INK
    s[h-1,2:w-2]=INK
    return s
def pool(a,cx,cy,big):
    # a small pool of warm light on the step below the lamp
    rx,ry=(11,4) if big else (9,3.4)
    for y in range(int(cy-ry)-1,int(cy+ry)+2):
        for x in range(int(cx-rx)-1,int(cx+rx)+2):
            d=((x-cx)/rx)**2+((y-cy)/ry)**2
            if d<=1 and 0<=y<a.shape[0] and 0<=x<a.shape[1]:
                k=0.34*(1-d)**1.2
                if ((x+y)%2==0 or d<0.35):                 # a dither, not a smooth gradient
                    a[y,x,:3]=(a[y,x,:3]*(1-k)+np.array(Y0[:3])*k).astype(np.uint8)
def make(lit):
    a=np.array(Image.open(SRC).convert('RGBA'))
    for i,(x,y) in enumerate(PTS):
        big=(i+1) in BIG; s=lamp(big,lit); h,w=s.shape[:2]
        if lit: pool(a,x,y+h+1,big)
        for yy in range(h):
            for xx in range(w):
                if s[yy,xx,3]: a[y-2+yy,x-w//2+xx]=s[yy,xx]
    return a
if __name__=='__main__':
    Image.fromarray(make(True)).save('art/pixellab-lights/descent_lamps_lit.png'); Image.fromarray(make(False)).save('art/pixellab-lights/descent_lamps_dark.png')
