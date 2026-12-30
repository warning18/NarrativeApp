"""Rain of arrows, plain version (no highlight): arrow_plain (3 sizes x 3 angles), arrow_planted (3 sizes x 3 leans, head hidden in the ground), dust puff (3 frames). By hand."""
import numpy as np, os, math
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
O='art/handoff/new-skills/rain_of_arrows/'
def sv(a,p): os.makedirs(os.path.dirname(p),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(p)
def hsh(a,b,c=0): return (((int(a)*73856093)^(int(b)*19349663)^(int(c)*83492791))%1000003)/1000003.0
INK=(9,10,20);WOOD=(173,119,87);WD=(122,72,65);STL=(129,151,150);STD=(87,114,119);F1=(173,119,87);F2=(129,151,150);F3=(122,72,65)
EARTH=(77,43,50);EARTH2=(122,72,65);SH=(21,16,30)
def arrow(length,ang,shaft,hw,hl,fl,fw,sink=0):
    """arrow pointing down, tip at the bottom, tilted by ang degrees from vertical (clockwise); if sink>0 the lowest `sink` px are in the ground (cut)"""
    side=int(length*1.5)+8; c=side//2
    th=math.radians(ang); dx,dy=math.sin(th),math.cos(th)      # direction tip-wards
    px,py=-dy,dx
    img=Image.new('RGBA',(side,side),(0,0,0,0)); d=ImageDraw.Draw(img)
    # u runs from the tail (0) to the tip (length); origin: centre of the canvas at mid-length
    def P(u,v): return (c+(u-length/2.0)*dx+v*px, c+(u-length/2.0)*dy+v*py)
    def poly(pts,col): d.polygon([P(*p) for p in pts],fill=col+(255,))
    poly([(0,-shaft/2.0),(length-hl,-shaft/2.0),(length-hl,shaft/2.0),(0,shaft/2.0)],WOOD)
    poly([(0,0),(length-hl,0),(length-hl,shaft/2.0),(0,shaft/2.0)],WD)
    # feathers: two swept vanes at the tail, grey-brown with a darker rib
    poly([(0,-fw),(fl,-shaft/2.0),(fl,0),(0,0)],F2); poly([(0,fw),(fl,shaft/2.0),(fl,0),(0,0)],F1)
    poly([(fl*0.35,-fw*0.55),(fl*0.8,-shaft/2.0),(fl*0.8,0),(fl*0.35,0)],F1); poly([(fl*0.35,fw*0.55),(fl*0.8,shaft/2.0),(fl*0.8,0),(fl*0.35,0)],F2)
    # dull steel head: a short diamond
    poly([(length-hl,-hw),(length-hl*0.45,-hw*0.8),(length,0),(length-hl*0.45,hw*0.8),(length-hl,hw)],STL)
    poly([(length-hl,0),(length-hl*0.45,0),(length,0),(length-hl*0.45,hw*0.8),(length-hl,hw)],STD)
    a=np.array(img)
    if sink:
        # the ground line: cut everything beyond `sink` px from the tip measured along the vertical of the canvas
        tipy=max(np.nonzero(a[...,3]>0)[0]); a[tipy-int(round(sink*dy))+1:]=0
    al=a[...,3]>0; ring=ndi.binary_dilation(al,structure=ndi.generate_binary_structure(2,1))&~al
    a[ring]=INK+(255,)
    ys,xs=np.nonzero(a[...,3]>0); return a[ys.min():ys.max()+1,xs.min():xs.max()+1]
SIZES={'front':(40,2,3,5,9,5),'mid':(30,2,2.4,4,7,4),'back':(22,1.5,2,3,5,3)}      # length, shaft, head half-width, head length, feather length, feather half-width
ANG=(-10,0,10)
for nm,(L,sh,hw,hl,fl,fw) in SIZES.items():
    for i,an in enumerate(ANG): sv(arrow(L,an,sh,hw,hl,fl,fw),O+f'arrow_plain_{nm}_a{i}.png')
# planted: the same arrow leaning 2-3 ways, head and the last 6-12 px in the ground (cut at the ground line), a few px of broken earth and a shadow at the foot
LEAN=(-18,6,20)
for nm,(L,sh,hw,hl,fl,fw) in SIZES.items():
    for i,an in enumerate(LEAN):
        sink=int(hl+L*0.22)
        a=arrow(L,an,sh,hw,hl,fl,fw,sink=sink); H,W=a.shape[:2]
        out=np.zeros((H+4,W+8,4),np.uint8); out[:H,4:4+W]=a
        # find the foot (lowest row's centre)
        ys,xs=np.nonzero(out[...,3]>0); fy=ys.max(); fx=int(round(xs[ys==fy].mean()))
        # broken earth: a couple of dark crumbs and a shadow line at the entry
        for dx in range(-3,4):
            x=fx+dx
            if 0<=x<out.shape[1]:
                out[fy+1,x]=(SH if abs(dx)<=2 else EARTH)+(255,)
                if abs(dx)<=1 and hsh(x,fy,3)<0.8: out[fy+2,x]=EARTH+(255,)
        for (dx,dy_,c) in ((-4,0,EARTH2),(4,0,EARTH2),(-3,-1,EARTH),(3,-1,EARTH),(5,1,EARTH)):
            x=fx+dx; y=fy+dy_
            if 0<=x<out.shape[1] and out[y,x,3]==0: out[y,x]=c+(255,)
        sv(out,O+f'arrow_planted_{nm}_a{i}.png')
# dust puff: 3 frames, stone greys, small
G1=(168,181,178);G2=(129,151,150);G3=(87,114,119);G4=(57,74,80)
def puff(f):
    W,H=20,12; a=np.zeros((H,W,4),np.uint8); cx=W/2.0
    r=[3.0,5.5,8.0][f]; h=[2.5,4.0,5.0][f]
    for y in range(H):
        for x in range(W):
            dxx=(x+0.5-cx)/r; dyy=(y+0.5-(H-3))/h
            d=dxx*dxx+dyy*dyy
            if y<H-2 and d<=1.0 and hsh(x,y,f)<(0.95 if f<2 else 0.6): a[y,x]=(G1 if dyy<-0.3 else (G2 if dyy<0.2 else G3))+(255,)
            elif d<=1.5 and y<H-1 and hsh(x,y,f+7)<(0.3 if f<2 else 0.18): a[y,x]=G4+(255,)
    if f==2:                                           # the last frame thins out into a few drifting specks
        for k in range(6): 
            x=int(cx+(hsh(k,1)-.5)*16); y=int(2+hsh(k,2)*5)
            if a[y,x,3]==0: a[y,x]=G2+(255,)
    return a
sv(np.concatenate([puff(i) for i in range(3)],1),O+'dust_puff_3f.png')
for i in range(3): sv(puff(i),O+f'dust_puff_f{i}.png')
# check at x2: a volley on the dark castle floor and on a lighter flagstone, with a foe
foe=Image.open('/tmp/fp/assets/visuals/foes_front/inquisition_warden_south.png').convert('RGBA')
S=2
def load(n): return Image.open(O+n).convert('RGBA')
for nm,bg in (('dark',(24,22,32,255)),('flag',(57,74,80,255))):
    cv=Image.new('RGBA',(460,200),bg); y_ground=170
    def paste(im,x,y): cv.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),(x,y))
    paste(foe,200,y_ground-foe.height*S+6)
    xs=[20,50,80,110,140,170,280,310,340,370,400,430]
    for k,x in enumerate(xs):
        sz=('front','mid','back')[k%3]
        if k<6: a=load(f'arrow_plain_{sz}_a{k%3}.png'); paste(a,x,20+(k*17)%70)
        else:
            a=load(f'arrow_planted_{sz}_a{k%3}.png'); paste(a,x,y_ground-a.height*S+4)
    paste(load('dust_puff_f1.png'),270,y_ground-18); paste(load('dust_puff_f2.png'),395,y_ground-20)
    cv.convert('RGB').save(O+f'arrows_check_x2_on_{nm}.png')
print('ok')
