"""Round 2 of the new-skill pieces, by hand from the PixelLab downloads (no further generation)."""
import numpy as np, os
from PIL import Image
from scipy import ndimage as ndi
R='art/pixellab-newskills/raw/'; O='art/handoff/new-skills/'
CREAM=(255,246,224,255); INK=(9,10,20,255)
def ld(p): return np.array(Image.open(p).convert('RGBA'))
def sv(a,path): os.makedirs(os.path.dirname(path),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(path)
def bbox(a):
    ys,xs=np.nonzero(a[...,3]>0); return xs.min(),xs.max()+1,ys.min(),ys.max()+1
def pale_edge(a,col=CREAM):
    al=a[...,3]>0; ring=ndi.binary_dilation(al,structure=ndi.generate_binary_structure(2,1))&~al
    o=a.copy(); o[ring]=col; return o
# 1. fire column: the PixelLab pillar (second try), 4 frames of edge flicker
fc=ld(R+'fire_col_s6/get_image_0.png'); x0,x1,y0,y1=bbox(fc); fc=fc[y0:y1]; H=fc.shape[0]
frames=[]
for k in range(4):
    f=np.zeros_like(fc)
    for y in range(H):
        dx=0
        if (y*7+k*3)%11==0: dx=1
        elif (y*5+k*4)%13==0: dx=-1
        f[y]=np.roll(fc[y],dx,axis=0)
    frames.append(f)
w=max(f.shape[1] for f in frames); sv(np.concatenate(frames,1),O+'pillar_of_fire/pillar_fire_col_4f.png'); print('fire column frame',fc.shape[1],'x',H)
# 2. fude: the handle and loop of the 5th-seed brush, a big pointed ink-soaked tip drawn by hand
br=ld(R+'fude_s5/get_image_0.png'); x0,x1,y0,y1=bbox(br)
cx=24; out=np.zeros((140,48,4),np.uint8)
hand=br[:,:,:]  # 48x140
ys=np.nonzero((br[...,3]>0).any(1))[0]; ytop=ys.min()
out[:]=br
# erase the old tip (below row 98) and draw: ferrule band then a teardrop of black ink
out[98:,:,3]=0
INKB=(13,17,26,255);INK2=(32,46,55,255);HI=(87,114,119,255);FERR=(122,72,65,255);FERH=(173,119,87,255)
for x in range(cx-3,cx+3): out[98,x]=FERR; out[99,x]=FERH
cxt=cx
for y in range(100,138):
    t=(y-100)/38.0
    w=int(round(7*np.sin(min(1,t*1.6)*np.pi/2)*(1-max(0,(t-.45))/0.55)**0.8+1))
    for x in range(cxt-w,cxt+w): out[y,x]=INKB
    out[y,cxt-w]=INK2 if w>1 else INKB
    if w>2: out[y,cxt-w+1]=HI if (y%4)<2 else INK2    # wet highlight on the left edge
sv(pale_edge(out),O+'ink_of_death/brush_fude.png')
# 3. ink stroke: black, thick wet start, dry end, a few drops, pale paper edge
st=ld(R+'ink_stroke_1/get_image_0.png'); ys=np.nonzero((st[...,3]>0).any(1))[0]; t0=min(max(ys.min()-1,0),2); st=st[t0:t0+22].copy()
vio=(st[...,3]>0)&(st[...,0].astype(int)>st[...,1].astype(int)+25)&(st[...,2].astype(int)>st[...,1].astype(int)+20)
st[vio,:3]=(13,17,26)
for (x,y) in ((111,4),(114,16),(108,18),(116,9)):
    if 0<=y<22: st[y,x]=(13,17,26,255); st[y,x+1]=(13,17,26,255)
big=np.zeros((24,124,4),np.uint8); big[1:23,2:122]=st
# wet sheen on the thick start
for x in range(8,40):
    col=np.nonzero(big[:,x,3]>0)[0]
    if len(col)>8: big[col.min()+2,x]=(57,74,80,255)
sv(pale_edge(big),O+'ink_of_death/ink_stroke.png')
# 4. light rays: three heights, thin, dithered fade upward, glowing foot
def ray(h,w=7):
    a=np.zeros((h,w+4,4),np.uint8); b4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.0
    cx=(w+4)//2
    for y in range(h):
        up=y/float(h-1)                           # 1 at the foot (bottom), 0 at the top
        keep=up**0.8
        for x in range(w+4):
            d=abs(x-cx+0.0)+0.0
            half=w/2.0*(0.55+0.45*up)+(1.2 if up>0.9 else 0)
            if d>half: continue
            if b4[y%4,x%4]>=keep*1.05 and up<0.97: continue
            core=d<half*0.35
            col=(255,246,224) if core else ((232,193,112) if d<half*0.8 else (222,158,65))
            if up>0.92: col=(255,246,224) if d<half*0.7 else (242,193,78)
            a[y,x]=col+(255,)
    return a
rays=[ray(30),ray(44),ray(58)]
W=sum(r.shape[1]+2 for r in rays); sheet=np.zeros((58,W,4),np.uint8); x=0
for r in rays:
    sheet[58-r.shape[0]:,x:x+r.shape[1]]=r; x+=r.shape[1]+2
sv(sheet,O+'saint_sword/light_rays_3.png')
for i,r in enumerate(rays): sv(r,O+f'saint_sword/light_ray_{i+1}.png')
# 5. arrow 10x36, feathers, pale edge
ar=np.zeros((36,10,4),np.uint8)
wood=(173,119,87,255);wd=(122,72,65,255);stl=(163,181,178,255);sd=(87,114,119,255);g1=(117,167,67,255);g2=(70,130,50,255);fe=(231,213,179,255)
for y in range(8,29): ar[y,4]=wood; ar[y,5]=wd
for y in range(0,12):                                    # fletching: two swept feathers each side
    for side,x0,dx in ((-1,4,-1),(1,5,1)):
        for j in range(1,4):
            xx=x0+dx*j; yy=y+ (j if y<8 else 0)
    # feathers as slanted vanes
for k in range(7):
    ar[k+1,3-min(k//2,2)]=g1; ar[k+1,2-min(k//3,1)]=g2
    ar[k+1,6+min(k//2,2)]=g1; ar[k+1,7+min(k//3,1)]=g2
for y in range(0,9): ar[y,4]=fe if y<3 else ar[y,4]; ar[y,5]=fe if y<3 else ar[y,5]
for y in range(29,35):                                   # steel head
    w=[2,3,3,2,1,1][y-29]
    for x in range(5-w+1,5+w): ar[y,x]=stl if x<5 else sd
ar[35,4]=sd
for y in range(3,29):
    if ar[y,4,3]==0: ar[y,4]=wood
sv(pale_edge(ar,fe),O+'rain_of_arrows/arrow_fall.png')
# 6. hammer sizes by hand from the huge one (same iron head): area resample, then snap to the huge's own colours, hard alpha
hh=ld(O+'berserkers_hammer/hammer_huge.png'); x0,x1,y0,y1=bbox(hh); crop=hh[y0:y1,x0:x1]
pal=np.unique(crop[crop[...,3]>0][:,:3],axis=0)
def snap(a):
    o=a.copy(); m=a[...,3]>0
    px=a[m][:,:3].astype(int); d=((px[:,None,:]-pal[None,:,:].astype(int))**2).sum(2); o[m,:3]=pal[d.argmin(1)]
    o[...,3]=np.where(a[...,3]>120,255,0); return o
def small(wh):
    w,h=wh; im=Image.fromarray(crop).resize((w,h),Image.BOX); a=np.array(im)
    a=snap(a)
    al=a[...,3]>0; ring=ndi.binary_dilation(al)&~al      # 1 px ink edge back
    a[ring]=INK; return a
for (w,h) in ((16,24),(24,36),(36,52),(52,72)):
    sv(small((w-2,h-2)).__class__ and np.pad(small((w-2,h-2)),((1,1),(1,1),(0,0))),O+f'berserkers_hammer/hammer_{w}x{h}.png')
# angles from the huge: up = turned half a turn (exact pixel flip), 45 degrees = nearest rotation then clean
up=hh[::-1,::-1].copy(); sv(up,O+'berserkers_hammer/hammer_huge_head_up.png')
im=Image.fromarray(hh); r=im.rotate(45,resample=Image.NEAREST,expand=True); a=np.array(r)
al=a[...,3]>0; lab,n=ndi.label(al); keep=lab==(1+int(np.argmax(ndi.sum(al,lab,range(1,n+1))))); a[~keep]=0
# remove single pixel spurs
nb=ndi.convolve(keep.astype(int),np.ones((3,3)),mode='constant')-keep
a[keep&(nb<=2),3]=0
x0,x1,y0,y1=bbox(a); sv(a[y0:y1,x0:x1],O+'berserkers_hammer/hammer_huge_45deg.png')
print('done')
