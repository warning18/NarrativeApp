"""Manuscript card family: four rarities, each its own PixelLab drawing (common = direction B, rare/epic/legendary = genF.py), edges cleaned and the legendary crown by hand; a manuscript card back 52x88. python3 cardH.py"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
R='art/pixellab-cards-boosters/rawC/'; O='art/handoff/card-manuscript/'
INK=H('090A14')
def clean(a,x0,x1,y0,y1,r=6):
    h,w=a.shape[:2]; yy,xx=np.mgrid[0:h,0:w]
    ins=(xx>=x0)&(xx<x1)&(yy>=y0)&(yy<y1)
    for cx,cy in ((x0+r,y0+r),(x1-r-1,y0+r),(x0+r,y1-r-1),(x1-r-1,y1-r-1)):
        zone=((xx<x0+r)&(xx<cx)|(xx>x1-r-1)&(xx>cx))&((yy<y0+r)&(yy<cy)|(yy>y1-r-1)&(yy>cy))
        ins&=~(zone&(((xx-cx)**2+(yy-cy)**2)>r*r))
    a[~ins]=0; edge=ins&~ndi.binary_erosion(ins,iterations=1); a[edge]=INK; return a
CROWN=["....k...k...k....","...kYk.kYk.kYk...","...kYkkkYkkkYk...","..kYyYYyYYyYyYk..","..kYYYYcYYYYYYk..","..kYyYYrYYyYYYk..","..kkkkkkkkkkkkk.."]
def stamp(a,rows,x0,y0,pal):
    for j,r in enumerate(rows):
        for i,ch in enumerate(r):
            if ch in pal and 0<=y0+j<a.shape[0]: a[y0+j,x0+i]=pal[ch]
def card_back():
    w,h=52,88; a=np.zeros((h,w,4),np.uint8); col=H
    a[:]=INK; a[1:-1,1:-1]=col('4D2B32'); a[2:-2,2:-2]=col('884B2B'); a[4:-4,4:-4]=col('C09473'); a[6:-6,6:-6]=col('4D2B32'); a[7:-7,7:-7]=col('E7D5B3')
    for x in range(8,w-8,4): a[5,x]=col('A53030'); a[h-6,x]=col('A53030')
    for y in range(8,h-8,4): a[y,5]=col('A53030'); a[y,w-6]=col('A53030')
    for (x,y,fx,fy) in ((8,8,0,0),(w-17,8,1,0),(8,h-17,0,1),(w-17,h-17,1,1)):
        for j in range(9):
            for i in range(9):
                if i==0 or j==0 or i==j or (i+j==8 and i<5): a[y+j if not fy else y+8-j, x+i if not fx else x+8-i]=col('4F8FBA') if (i+j)%2 else col('A53030')
    cx,cy=w//2,h//2
    for d in range(-9,10):
        a[cy,cx+d]=col('884B2B'); a[cy+d*2 if abs(d*2)<20 else cy,cx]=col('884B2B')
    for dy in range(-6,7):
        for dx in range(-6,7):
            r=abs(dx)+abs(dy)
            if r<=6 and (abs(dx)<=1 or abs(dy)<=1 or abs(abs(dx)-abs(dy))<=1): a[cy+dy,cx+dx]=col('A53030')
            if r<=3: a[cy+dy,cx+dx]=col('E7D5B3')
            if r<=1: a[cy+dy,cx+dx]=col('884B2B')
    return a
if __name__=='__main__':
    import os; os.makedirs(O,exist_ok=True)
    out={}
    out['common']=clean(np.array(Image.open(R+'E_B_0_s1.png').convert('RGBA')),5,211,5,395)
    for k in ('rare','epic','legendary'): out[k]=clean(np.array(Image.open(R+f'F_{k}_0_s1.png').convert('RGBA')),8,208,10,391)
    pal={'k':INK,'Y':H('F2C14E'),'y':H('DE9E41'),'c':H('FFF6E0'),'r':H('A53030')}
    stamp(out['legendary'],CROWN,100,0,pal)
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_{k}_216x400.png')
    cb=card_back(); Image.fromarray(cb).save(O+'card_back_manuscript_52x88.png')
    B=Image.new('RGBA',(5*440,820),(52,60,76,255))
    for i,k in enumerate(('common','rare','epic','legendary')): B.alpha_composite(Image.fromarray(out[k]).resize((432,800),Image.NEAREST),(i*440+4,4))
    B.alpha_composite(Image.fromarray(cb).resize((208,352),Image.NEAREST),(4*440+60,4))
    B.convert('RGB').save('docs/art/boards/card-manuscript-family.png')
