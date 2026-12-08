"""Orc test 5b by code on every frame: the same widening as test 5 and the short haircut, plus an outline clean-up. python3 art/pixellab-hero-adult/orc_bulk.py [warrior]"""
import sys,os
import numpy as np
from PIL import Image
HAIR={(59,64,67),(35,37,42),(111,90,76),(84,68,67),(47,50,53),(123,105,91),(143,118,101)}
OUT=(1,0,0,255)
def isgreen(p):return p[3]>0 and int(p[1])>int(p[0])+20 and int(p[1])>int(p[2])+20
def ishair(p):return p[3]>0 and tuple(int(v) for v in p[:3]) in HAIR
def outline(a,box):
    """one pixel outline around the opaque pixels inside box (x0,y0,x1,y1); removes outline specks that touch nothing."""
    h,w=a.shape[:2];x0,y0,x1,y1=box
    for y in range(y0,y1):
        for x in range(x0,x1):
            if a[y,x,3]==0:
                nb=[a[yy,xx] for yy,xx in((y-1,x),(y+1,x),(y,x-1),(y,x+1)) if 0<=yy<h and 0<=xx<w]
                if any(p[3]>0 and tuple(int(v) for v in p[:3])!=(1,0,0) for p in nb):a[y,x]=OUT
def haircut(a,d):
    h,w=a.shape[:2]
    if d in('south','south-east','south-west'):
        for y in range(8,19):
            xs=[x for x in range(w) if isgreen(a[y,x])]
            if not xs:continue
            xl,xr=min(xs),max(xs)
            for x in range(8,xl-1):a[y,x]=(0,0,0,0)
            for x in range(xr+2,40):a[y,x]=(0,0,0,0)
            a[y,xl-1]=OUT;a[y,xr+1]=OUT
    else:
        # profile and back views: the hair falls behind and below the head; keep the cap (rows 0..12) and cut the hair below it
        cut=13 if d in('north','north-east','north-west') else 12
        for y in range(cut,24):
            for x in range(w):
                if ishair(a[y,x]) or (tuple(int(v) for v in a[y,x,:3])==(1,0,0) and a[y,x,3]>0 and y<22 and not any(isgreen(a[yy,xx]) for yy,xx in((y-1,x),(y+1,x),(y,x-1),(y,x+1)) if 0<=yy<h and 0<=xx<w)):
                    # keep a neck (skin) and the collar: only hair and the outline around it go
                    a[y,x]=(0,0,0,0)
        if d in('north','north-east','north-west'):
            cx=(min(x for x in range(w) if a[8,x,3]>0)+max(x for x in range(w) if a[8,x,3]>0))//2
            for y in range(cut,cut+4):
                for x in range(cx-3,cx+3):a[y,x]=(63,94,58,255)     # a neck of orc skin
    return a
def stretch(im,bands):
    out=Image.new('RGBA',im.size,(0,0,0,0))
    for y in range(im.height):
        f=1.0
        for y0,y1,ff in bands:
            if y0<=y<y1:f=ff
        row=[im.getpixel((x,y)) for x in range(im.width)]
        xs=[x for x in range(im.width) if row[x][3]>0]
        if not xs:continue
        if f==1.0:
            for x in range(im.width):out.putpixel((x,y),row[x])
            continue
        x0,x1=min(xs),max(xs);wd=x1-x0+1;nw=int(round(wd*f))
        seg=Image.new('RGBA',(wd,1));[seg.putpixel((i,0),row[x0+i]) for i in range(wd)]
        seg=seg.resize((nw,1),Image.NEAREST);c=(x0+x1)/2;sx=int(round(c-nw/2))
        for i in range(nw):
            if 0<=sx+i<im.width:out.putpixel((sx+i,y),seg.getpixel((i,0)))
    return out
BANDS=[(15,19,1.25),(19,32,1.38),(32,45,1.28)]
def process(im,d):
    a=np.array(im.convert('RGBA')).copy();a=haircut(a,d);outline(a,(6,0,42,24))
    return stretch(Image.fromarray(a),BANDS)
if __name__=='__main__':
    c=sys.argv[1] if len(sys.argv)>1 else 'warrior'
    D=['south','south-east','east','north-east','north','north-west','west','south-west']
    os.makedirs(f'art/pixellab-hero-adult/orc_{c}',exist_ok=True)
    for d in D:
        src=f'art/pixellab-hero-doll/turntable/orc_{c}/{d}.png'
        process(Image.open(src),d).save(f'art/pixellab-hero-adult/orc_{c}/{d}.png')
