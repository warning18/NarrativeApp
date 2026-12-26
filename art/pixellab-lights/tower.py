"""The tower front with 30 equal windows (Maps' brief): facade drawn by code on plate_c3's stone. python3 tower.py [lit|dark] -> out png
Floors run left to right, bottom to top. Row k (0 bottom): box y = 242-24k..260-24k; columns centred x 63, 90, 117; box 14x18."""
import sys,numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); N0=H('10141F'); N1=H('151D28'); N2=H('202E37'); G1=H('394A50'); G2=H('577277'); G3=H('819796'); B0=H('172038'); B1=H('253A5E'); B2=H('3C5E8B')
R0=H('7A4841'); R1=H('CF573C'); O1=H('DA863E'); Y0=H('DE9E41'); Y1=H('E8C170'); Y2=H('F2C14E'); CR=H('FFF6E0'); BR1=H('4D2B32')
SRC='/tmp/mainassets/assets/visuals/tower_plates/plate_c3.png'
def base():
    a=np.array(Image.open(SRC).convert('RGBA')); 
    x0,x1,y0,y1=50,130,22,262                      # the facade block replaced
    # facade: dark blue panel with a faint vertical gradient, stone piers and ledges
    for y in range(y0,y1):
        t=(y-y0)/(y1-y0)
        for x in range(x0,x1): a[y,x]=B0 if (x+y)%7 else N1
    for x in (x0,x0+1,x1-2,x1-1): a[y0:y1,x]=G1
    a[y0:y1,x0+2]=G2; a[y0:y1,x1-3]=N2
    # piers between window columns and ledges between rows
    for cx in (63,90,117):
        pass
    for k in range(10):
        by=242-24*k
        a[by-4:by-2,x0+2:x1-2]=G1; a[by-4,x0+2:x1-2]=G2          # ledge above each row
        a[by+19:by+21,x0+2:x1-2]=N2
    return a
def window(a,cx,top,lit,key=False,seed=0):
    x0=cx-7; y0=top                                  # box 14 x 18
    # stone frame (arched top)
    for y in range(18):
        for x in range(14):
            xx,yy=x0+x,y0+y
            edge=(x<2 or x>=12 or y>=16 or y<2)
            arch=0
            if y<3: arch=[4,2,1][y]                  # arch corners cut
            if x<arch or x>=14-arch: continue
            a[yy,xx]=G1 if edge else INK
    for x in range(14):
        if 5<=x<9 or True: pass
    a[y0:y0+2,x0+3:x0+11]=G2 if True else G1          # lit top of the arch
    a[y0+2:y0+16,x0+2]=G2                              # light left edge of the frame
    # opening 10 x 14 inside (x0+2..x0+11, y0+2..y0+15), arched
    for y in range(14):
        for x in range(10):
            xx,yy=x0+2+x,y0+2+y
            cut=[3,1,1,0][y] if y<4 else 0
            if y<2 and (x<2-y or x>=10-(2-y)): a[yy,xx]=G1; continue
            if lit:
                t=y/13
                # a hot core in the lower middle, deeper orange at the edges, a dark mullion and a sill
                d=abs(x-4.5)/5
                v=(1-d)*0.75+(0.35*(1-t))
                c=CR if v>1.05 else Y2 if v>0.92 else Y1 if v>0.78 else Y0 if v>0.62 else O1 if v>0.5 else R1 if v>0.38 else R0
                a[yy,xx]=c
            else:
                a[yy,xx]=N0 if (x+y)%5 else INK
    # mullion and sill
    mx=x0+2+4
    a[y0+3:y0+16,mx:mx+2]=INK if lit else N2
    if lit: a[y0+8,x0+2:x0+12]=BR1                     # a crossbar
    a[y0+15,x0+2:x0+12]=INK                            # the sill
    if key: a[y0-2:y0,cx-2:cx+2]=G3; a[y0-3,cx-1:cx+1]=G3  # a keystone
def calm_sides(a):
    # outside the facade nothing glows: warm pixels become dark stone (the two lanterns in the top corners stay)
    h,w=a.shape[:2]
    for y in range(28,h):
        for x in range(w):
            if 50<=x<130 and y<262: continue
            r,g,b=int(a[y,x,0]),int(a[y,x,1]),int(a[y,x,2])
            if r>g+25 and r>110 and r>b+30:
                a[y,x]=N0 if y<250 else N1
    return a
def make(lit):
    a=base(); calm_sides(a)
    for k in range(10):
        top=242-24*k
        for c,cx in enumerate((63,90,117)):
            floor=3*k+c+1
            window(a,cx,top,lit,key=floor in (5,10,15,20,25,30),seed=floor)
    # the door stays plate_c3's (below the lowest row); a darker doorway in the dark plate is c3's own
    return a
if __name__=='__main__':
    for lit in (True,False):
        Image.fromarray(make(lit)).save(f'art/pixellab-lights/tower_code_{"lit" if lit else "dark"}.png')
