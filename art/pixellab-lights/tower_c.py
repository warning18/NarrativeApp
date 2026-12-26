"""Tower C: plate_c3 itself, its middle column made regular: 10 rows x 3 windows (floors 1-30), the door below them. By code, 0 gens.
Rows are rebuilt from c3's own row strips (left/right windows as drawn, the middle window copied from the left or right one),
compressed to a 23 px pitch; the door sits on a stone plinth under the lowest row; the stairs follow.
python3 tower_c.py  -> tower_C_lit.png, tower_C_dark.png (pixel-identical outside the 30 windows)"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
SRC='/tmp/mainassets/assets/visuals/tower_plates/plate_c3.png'
c3=np.array(Image.open(SRC).convert('RGB'))
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
INK=H('090A14'); N1=H('151D28'); N2=H('202E37'); G1=H('394A50'); G2=H('577277'); G3=H('819796')
# c3's left-column window rows (top y of each window), top row first; door row last
LTOP=[17,42,67,92,118,143,168,194,220,247]
PITCH=23; TOP0=26                    # new window tops: 26, 49, ... 233
# c3's windows with the strongest flames (window top y, column x): the lit rows 4-9 of c3, left and right columns
STRONG=[(194,63),(220,117),(247,63),(194,117),(220,63),(247,117),(143,117)]
XL,XR=52,128                         # the facade strip that is rebuilt
def win_cell(src,y0,xc):             # a window with its frame: 24 wide x 23 tall around column centre xc
    return src[y0-2:y0+21, xc-12:xc+12].copy()
def build():
    out=c3.copy()
    # 1. clear the facade strip below the title bar down to the plinth: start from the plain wall of c3 (a tall recess texture)
    wall=c3[36:42,XL:XR].copy()             # the plain stone between c3's first two window rows
    for y in range(14,256): out[y,XL:XR]=wall[(y-14)%wall.shape[0]]
    # 2. rows
    for r in range(10):
        s=1 if r==0 else r                # c3's first row is clipped by the title bar: use the next one for the top row
        y0=TOP0+PITCH*r; sy=LTOP[s]
        strip=c3[sy-3:sy+20, XL:XR].copy()    # 23 rows: 3 above, the window (20), the ledge is added below
        out[y0-3:y0+20, XL:XR]=strip
        # every window gets one of c3's strong flames (a few shapes, varied), so all 30 read as lit
        # the middle column's recess and frame: a copy of the neighbouring column's cell of the same row
        mcell=c3[sy-3:sy+20, (63 if r%2==0 else 117)-12:(63 if r%2==0 else 117)+12].copy()
        out[y0-3:y0+20, 90-12:90+12]=mcell
        for col,xc in enumerate((63,90,117)):
            ssy,sxc=STRONG[(r*3+col*2+r//3)%len(STRONG)]
            out[y0:y0+20, xc-7:xc+7]=c3[ssy:ssy+20, sxc-7:sxc+7]       # just the window, so the row keeps its own surround
        # ledge below the row (3 px), over the piers' gaps too
        out[y0+20,XL:XR]=G2; out[y0+21,XL:XR]=G1; out[y0+22,XL:XR]=N2
        # keep the piers continuous: copy c3's pier columns (x 74..79 and 101..107) from the strip as drawn
    return out
def plinth_and_door(out):
    # stone plinth under the lowest row: c3's own side-wall bricks tiled, a ledge on top, c3's door in the middle, then c3's stairs
    y_top=26+PITCH*9+23+1                 # first row below the lowest ledge
    brick=c3[196:252,2:46].copy()         # a plain patch of c3's brick wall (side wall)
    for y in range(y_top,296):
        for x in range(XL,XR): out[y,x]=brick[(y-y_top)%brick.shape[0],(x-XL)%brick.shape[1]]
    out[y_top,XL:XR]=G2; out[y_top+1,XL:XR]=G1
    door=c3[247:282,76:104].copy()        # c3's door block (28 wide x 35 tall); drop 5 plain rows to make it 30 tall
    door=np.concatenate([door[:12],door[17:]],axis=0)
    dy=y_top+4
    out[dy:dy+30,76:104]=door
    # c3's stairs/path: its top 24 rows, from y 296
    stairs=c3[282:306,44:136].copy()
    out[296:320,44:136]=stairs
    return out
def boxes():
    b=[]
    for r in range(10):
        y0=TOP0+PITCH*r
        for xc in (63,90,117): b.append((xc,y0,r))
    return b
def dim_candles(out):
    # the small side candles stay lit, dimmer (they must not read as floors)
    a=out.astype(int); warm=(a[...,0]>110)&(a[...,0]>a[...,2]+30)
    m=warm.copy(); m[:,48:132]=False; m[:30,:]=False
    lab,n=ndi.label(ndi.binary_dilation(m,iterations=1),structure=np.ones((3,3)))
    for i,o in enumerate(ndi.find_objects(lab)):
        sz=int(ndi.sum(m,lab,i+1))
        if sz<=34:
            for y in range(o[0].start,o[0].stop):
                for x in range(o[1].start,o[1].stop):
                    if warm[y,x]: out[y,x]=(a[y,x]*0.5+np.array(N1)*0.5).astype(np.uint8)
    return out
def make(lit):
    out=dim_candles(plinth_and_door(build()))
    if not lit:
        a=out.astype(int)
        for xc,y0,r in boxes():
            for y in range(y0-3,y0+20):
                for x in range(xc-9,xc+9):
                    R,G,B=a[y,x]; lum=(0.3*R+0.59*G+0.11*B)/255
                    if R>G+14 or lum>0.42:
                        k=min(4,int(lum*5.5)); out[y,x]=[INK,H('10141F'),N1,N2,G1][k]
        for y in range(14,262):
            for x in range(XL,XR):
                R,G,B=out[y,x].astype(int)
                if R>140 and R>B+40: out[y,x]=N2
    return out
if __name__=='__main__':
    for lit in (True,False): Image.fromarray(make(lit)).save(f'art/pixellab-lights/tower_C_{"lit" if lit else "dark"}.png')
