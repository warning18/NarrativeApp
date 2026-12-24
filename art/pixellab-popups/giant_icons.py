"""Own icon (32x32) and head (32x24) for tower_lantern_giant and tower_banner_shroud, redrawn by hand in code from the approved giants (a crop did not read at this size). 0 gens."""
import numpy as np
from PIL import Image
O='art/handoff/giant-icons/'
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); N0=H('10141F'); N1=H('151D28'); N2=H('202E37'); G1=H('394A50'); G2=H('577277'); G3=H('819796'); G4=H('A8B5B2'); G5=H('C7CFCC'); W=H('EBEDE9')
B0=H('172038'); B1=H('253A5E'); B2=H('3C5E8B'); B3=H('4F8FBA'); T2=H('73BED3')
Y1=H('F2C14E'); Y2=H('E8C170'); Y3=H('DE9E41'); CR=H('FFF6E0'); BR1=H('4D2B32'); BR2=H('7A4841'); BR3=H('AD7757')
def cv(w,h): return np.zeros((h,w,4),np.uint8)
def ell(a,cx,cy,rx,ry,c):
    h,w=a.shape[:2]
    for y in range(h):
        for x in range(w):
            if ((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2<=1: a[y,x]=c
def rect(a,x0,y0,x1,y1,c): a[y0:y1+1,x0:x1+1]=c
def outline(a):
    al=a[...,3]>0; pad=np.pad(al,1); ring=np.zeros_like(pad)
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)): ring|=np.roll(np.roll(pad,dx,1),dy,0)
    ring&=~pad; ring=ring[1:-1,1:-1]; a[ring]=INK; return a
def lit(a,mask_fn,light,dark):
    # light top-left edge / dark bottom-right edge on the filled shape
    al=a[...,3]>0; h,w=al.shape
    for y in range(h):
        for x in range(w):
            if al[y,x] and mask_fn(a[y,x]):
                up=y==0 or not al[y-1,x]; lf=x==0 or not al[y,x-1]; dn=y==h-1 or not al[y+1,x]; rt=x==w-1 or not al[y,x+1]
                if up or lf: a[y,x]=light
                elif dn or rt: a[y,x]=dark
def robe(a,y0,x0,x1,c,hi,dk):
    for y in range(y0,a.shape[0]):
        t=(y-y0)/(a.shape[0]-y0); inset=int(3*(1-t)) 
        rect(a,x0+inset,y,x1-inset,y,c)
    lit(a,lambda p:tuple(p)==c,hi,dk)
def lantern_head(a,cx,cy,rx,ry):
    ell(a,cx,cy,rx,ry,B0)                                  # the dark inside of the cage
    ell(a,cx,cy,rx,ry,N1)
    for dx in (-rx*0.55,0,rx*0.55):                        # bars
        for y in range(int(cy-ry),int(cy+ry)):
            x=int(round(cx+dx*np.sqrt(max(0,1-((y+.5-cy)/ry)**2)))); 
            if 0<=x<a.shape[1]: a[y,x]=G1
    for yy in (cy-ry*0.45,cy+ry*0.55):                     # hoops
        y=int(yy)
        for x in range(a.shape[1]):
            if ((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2<=1: a[y,x]=G2
    # the flame in the middle, a glow under it
    fx,fy=int(cx),int(cy)
    ell(a,fx,fy+1.5,3.4,3.2,Y3); ell(a,fx,fy+1.5,2.4,2.4,Y1)
    a[fy-3:fy,fx-1:fx+1]=Y1; a[fy-4,fx-1:fx+1]=Y2; a[fy-5,fx]=Y2
    a[fy:fy+3,fx-1:fx+1]=CR
    # a lit top-left of the cage ring
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            e=((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2
            if 0.78<=e<=1 and x<cx and y<cy: a[y,x]=G3
            elif 0.78<=e<=1 and (x>=cx or y>=cy): a[y,x]=G1
def icon_lantern():
    a=cv(32,32); robe(a,20,3,28,B1,B2,B0); rect(a,15,20,16,31,B0)         # shoulders, a seam
    for x in (7,24): a[24:30,x]=B0
    lantern_head(a,16,11,9,10); a[2,15:17]=G3                              # the ring on top
    return outline(a)
def head_lantern():
    a=cv(32,24); robe(a,17,3,28,B1,B2,B0); lantern_head(a,16,9,10,8.5); a[0,15:17]=G3
    return outline(a)
def hood(a,cx,cy,rx,ry,snow=True):
    ell(a,cx,cy,rx,ry,G1)
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            e=((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2
            if e<=1 and (x+y<cx+cy-4): a[y,x]=G2
    ell(a,cx+0.5,cy+2,rx*0.55,ry*0.62,N0); ell(a,cx+0.5,cy+2.5,rx*0.42,ry*0.5,INK)   # the empty hood
    if snow:
        for y in range(a.shape[0]):
            for x in range(a.shape[1]):
                e=((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2
                if e<=1 and y<cy-ry*0.45: a[y,x]=W if (x+y)%5 else G5
def icon_shroud():
    a=cv(32,32)
    robe(a,21,2,29,N2,G1,N1)                                              # dark shoulders
    rect(a,12,21,19,31,BR2); rect(a,12,21,13,31,BR3); rect(a,18,24,19,31,BR1)  # the brown banner strip
    for x in range(2,30): 
        if a[21,x,3]: a[21,x]=W if x%3 else G5                           # snow on the shoulders
        if a[22,x,3] and x%2: a[22,x]=G5
    hood(a,16,11,9,10); return outline(a)
def head_shroud():
    a=cv(32,24); robe(a,18,3,28,N2,G1,N1)
    for x in range(3,29):
        if a[18,x,3]: a[18,x]=W if x%3 else G5
    hood(a,16,9,10,9); return outline(a)
if __name__=='__main__':
    items={'tower_lantern_giant.png':icon_lantern(),'tower_lantern_giant_head.png':head_lantern(),'tower_banner_shroud.png':icon_shroud(),'tower_banner_shroud_head.png':head_shroud()}
    Wd=Image.new('RGBA',(4*150+10,170),(30,40,52,255)); x=6
    for n,a in items.items():
        im=Image.fromarray(a); im.quantize(colors=24,method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE).save(O+n); im=Image.open(O+n).convert('RGBA'); Wd.alpha_composite(im.resize((im.width*4,im.height*4),Image.NEAREST),(x,4)); Wd.alpha_composite(im,(x,140)); x+=150
    Wd.convert('RGB').save('/tmp/gicons.png')
