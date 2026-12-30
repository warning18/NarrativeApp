"""Round 3 (UX-2's final list): arrow 6x40, light shafts a/b/c, fire tile 40x16, slanted brush 44x160, ink stroke 140x30, hammers in angles. By hand; no generation."""
import numpy as np, os
from PIL import Image, ImageDraw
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
def ink_edge(a,col=INK):
    al=a[...,3]>0; ring=ndi.binary_dilation(al,structure=ndi.generate_binary_structure(2,1))&~al
    o=a.copy(); o[ring]=col; return o
def soften(a):
    o=a.copy(); H,W=a.shape[:2]
    for y in range(H):
        for x in range(W):
            if tuple(o[y,x])==CREAM:
                h=((x*73856093)^(y*19349663))%100
                if h<26: o[y,x]=(0,0,0,0)                    # broken in places
                elif h<60: o[y,x]=(184,172,146,255)          # duller paper
                else: o[y,x]=(206,196,170,255)
    return o
# arrow 6x40: long, tip down, feathers on top
ar=np.zeros((40,6,4),np.uint8)
wood=(173,119,87,255);wd=(122,72,65,255);stl=(163,181,178,255);sd=(87,114,119,255);g1=(117,167,67,255);g2=(70,130,50,255);fe=(231,213,179,255)
for y in range(8,33): ar[y,2]=wood; ar[y,3]=wd
for k in range(8):                                      # feathers: two swept vanes, notched
    ar[k,1 if k%3 else 0]=g1; ar[k,4 if k%3 else 5]=g1
    ar[k,2]=g2; ar[k,3]=g2
for k in range(8,11): ar[k,1]=g2; ar[k,4]=g2
for y in range(33,39):
    w=[1,2,2,2,1,1][y-33]
    for x in range(3-w+0,3+w): ar[y,x]=stl if x<3 else sd
ar[39,2]=sd
sv(ar,O+'rain_of_arrows/arrow_fall.png')
# light shafts a/b/c: 8 px wide, 22/32/44 tall, glowing upward (bright core, dithered edges), cream / pale gold, white core
def shaft(h,w=8):
    a=np.zeros((h,w,4),np.uint8); b4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.0
    for y in range(h):
        g=y/float(h-1)                                  # 0 top .. 1 foot
        half=w/2.0*(0.35+0.65*min(1,g*1.5))             # pointed top
        for x in range(w):
            d=abs(x+0.5-w/2.0)
            if d>half: continue
            if g<0.45 and b4[y%4,x%4]>=0.35+g: continue  # dither out toward the top
            col=(255,246,224) if d<half*0.4 else ((231,213,179) if d<half*0.75 else (232,193,112))
            if g>0.9: col=(255,246,224) if d<half*0.7 else (242,193,78)
            a[y,x]=col+(255,)
    return a
for n,h in (('a',22),('b',32),('c',44)): sv(shaft(h),O+f'saint_sword/light_grave_{n}.png')
# fire tile 40x16 x4: the pillar's middle made seamless (palindrome of 8 rows), frames rolled 4 rows
col=ld(O+'pillar_of_fire/pillar_fire_col_4f.png'); fw=col.shape[1]//4; f0=col[:,:fw]
mid=f0[60:68]; tile=np.concatenate([mid,mid[::-1]],0)
fr=[np.roll(tile,4*k,axis=0) for k in range(4)]
sv(np.concatenate(fr,1),O+'pillar_of_fire/pillar_fire_mid_40x16_4f.png')
# brush 44x160: longer straight bamboo handle (a repeated segment), then sheared into a slant (tip bottom-left, handle top-right)
br=ld(O+'ink_of_death/brush_fude.png'); x0,x1,y0,y1=bbox(br); b=br[y0:y1,x0:x1]
seg=b[24:44]                                           # a bamboo segment of the handle
b=np.concatenate([b[:24],seg,seg,b[24:]],0) if b.shape[0]<160 else b
b=b[:160] if b.shape[0]>160 else np.pad(b,((0,160-b.shape[0]),(0,0),(0,0)))
Wd=44; can=np.zeros((160,Wd,4),np.uint8); cx0=Wd-b.shape[1]-6
for y in range(160):
    dx=int(round((159-y)*0.13))                       # top shifted right
    xs=cx0+dx - 0
    row=b[y]
    for x in range(b.shape[1]):
        xx=xs+x-int(round(159*0.13*0.5))
        if 0<=xx<Wd and row[x,3]: can[y,xx]=row[x]
sv(soften(can),O+'ink_of_death/brush_huge.png')
# ink stroke 140x30: thick black, slight wave, thick start, dry broken end, drops, cream edge
st=ld(O+'ink_of_death/ink_stroke.png')[1:-1,2:-2]       # the 120x22 without the cream edge ring
al=st[...,3]>0
core=np.where(al[...,None],np.array(INK),0)
stv=st.copy(); stv[...,3]=np.where(al,255,0); stv[al,:3]=(13,17,26)
body=np.zeros((30,140,4),np.uint8)
# stretch the thick middle by repeating columns 30..70, thicken by a vertical dilation of 2 on the thick part
cols=[stv[:,x] for x in range(stv.shape[1])]
seq=cols[:60]+cols[30:70]+cols[60:]
for x,c in enumerate(seq[:140]):
    cc=c
    a=cc[:,3]>0
    if x<95: a=ndi.binary_dilation(a,structure=np.ones(5,bool)) if a.any() else a
    col=np.zeros((22+8,4),np.uint8); col[:,3]=0
    tmp=np.zeros((30,4),np.uint8); tmp[4:26]=cc
    if x<95:
        m=ndi.binary_dilation(tmp[:,3]>0,iterations=2); tmp[m,:3]=(13,17,26); tmp[m,3]=255
    wave=int(round(1.6*np.sin(x/22.0)))
    body[:,x]=np.roll(tmp,wave,axis=0)
for k in range(6):                                      # a sheen on the wet thick start
    xx=10+k*9; ys_=np.nonzero(body[:,xx,3]>0)[0]
    if len(ys_)>10: body[ys_.min()+3,xx:xx+6]=(57,74,80,255)
for (x,y) in ((118,5),(124,24),(131,9),(128,19)):
    body[y:y+2,x:x+2]=(13,17,26,255)
sv(soften(pale_edge(body)),O+'ink_of_death/ink_stroke.png')
# hammers: 4 small sizes as their own drawings, each in 3 angles (-20, 45, 95->90 lossless); huge in 4 (-20, 30, 65, 90)
STL=(163,181,178);STD=(87,114,119);STH=(199,207,204);WOOD=(173,119,87);WD=(122,72,65);BAND=(77,43,50)
def hammer_upright(w,h,hw):
    """head up, drawn as a w x h sprite; handle centred; returns RGBA"""
    a=np.zeros((h,w,4),np.uint8); hh=max(6,int(round(h*0.34))); cx=w//2
    for y in range(hh):
        for x in range(w):
            c=STL
            if y<max(1,hh//5): c=STH
            if y>=hh-max(2,hh//4): c=STD
            if x<max(1,w//12) or x>=w-max(1,w//12): c=STD
            a[y,x]=c+(255,)
    hx0=cx-hw//2
    for y in range(hh,h):
        for x in range(hx0,hx0+hw): a[y,x]=(WD if x>=hx0+hw-max(1,hw//3) else WOOD)+(255,)
    for y in range(hh+3,h-2,max(5,h//6)):
        for x in range(hx0,hx0+hw): a[y,x]=BAND+(255,)
    a=ink_edge(a); return a
def rot_clean(can,ang,k=6):
    side=can.shape[0]; c=side/2.0
    big=Image.fromarray(can).resize((side*k,side*k),Image.NEAREST)
    r=np.array(big.rotate(-ang,resample=Image.NEAREST,center=(c*k,c*k),expand=False))
    out=np.zeros_like(can)
    blocks=r.reshape(side,k,side,k,4).transpose(0,2,1,3,4).reshape(side,side,k*k,4)
    for y in range(side):
        for x in range(side):
            b=blocks[y,x]; al=b[:,3]>0
            if al.sum()*2<=k*k: continue
            vals,cnt=np.unique(b[al],axis=0,return_counts=True); out[y,x]=vals[cnt.argmax()]
    return out
def pose(sprite,ang,pivot,side):
    """paste sprite on a square canvas with the pivot at its centre, rotate clockwise by ang (nearest), clean"""
    can=np.zeros((side,side,4),np.uint8); h,w=sprite.shape[:2]
    c=side//2; px,py=pivot; oy,ox=c-py,c-px
    can[oy:oy+h,ox:ox+w]=sprite
    if ang==0: return can
    if ang==90: return np.rot90(can,-1).copy()
    a=rot_clean(can,ang)
    al=a[...,3]>0; nb=ndi.convolve(al.astype(int),np.ones((3,3)),mode='constant')-al
    a[al&(nb<=2),3]=0
    return a
os.makedirs(O+'berserkers_hammer/angles',exist_ok=True)
def hammer_poly(w,h,hw,ang):
    side=2*(h+4); c=side//2; import math
    th=math.radians(ang); sx,sy=math.sin(th),-math.cos(th)         # direction from the pivot to the head (clockwise from up)
    px,py=-sy,sx                                                    # perpendicular
    hh=max(6,int(round(h*0.34))); L=h-hh
    def P(u,v): return (c+0.5+u*sx+v*px, c+0.5+u*sy+v*py)          # u along the handle, v across
    img=Image.new('RGBA',(side,side),(0,0,0,0)); d=ImageDraw.Draw(img)
    def poly(u0,u1,v0,v1,col): d.polygon([P(u0,v0),P(u1,v0),P(u1,v1),P(u0,v1)],fill=col+(255,))
    poly(0,L,-hw/2.0,hw/2.0,WOOD); poly(0,L,hw/2.0-max(1,hw//3),hw/2.0,WD)
    for u in range(max(5,h//6)+2,L-1,max(5,h//6)): poly(u,u+1.2,-hw/2.0,hw/2.0,BAND)
    poly(L,h,-w/2.0,w/2.0,STL); poly(h-max(1,hh//5),h,-w/2.0,w/2.0,STH); poly(L,L+max(2,hh//4),-w/2.0,w/2.0,STD)
    poly(L,h,-w/2.0,-w/2.0+max(1,w/12.0),STD); poly(L,h,w/2.0-max(1,w/12.0),w/2.0,STD)
    return ink_edge(np.array(img))

for (w,h,hw) in ((16,24,2),(24,36,3),(36,52,4),(52,72,5)):
    up=hammer_upright(w,h,hw); side=2*(h+4)
    for i,ang in enumerate((-20,45,90)):
        sv(hammer_poly(w,h,hw,ang) if ang not in (90,) else pose(up,ang,(w//2,h-1),side),O+f'berserkers_hammer/angles/hammer_{w}_a{i}.png')
hu=ld(O+'berserkers_hammer/hammer_huge_head_up.png'); x0,x1,y0,y1=bbox(hu); hs=hu[y0:y1,x0:x1]; hh_,ww_=hs.shape[:2]
side=2*(hh_+6)
for i,ang in enumerate((-20,30,65,90)):
    sv(pose(hs,ang,(ww_//2,hh_-1),side),O+f'berserkers_hammer/angles/hammer_96_a{i}.png')
sv(pose(hs,45,(ww_//2,hh_-1),side),O+'berserkers_hammer/angles/hammer_96_45.png')
open(O+'berserkers_hammer/angles/PIVOT.txt','w').write('Each file is a square canvas; the pivot (bottom centre of the handle) is the canvas centre (side//2, side//2). Angles clockwise from upright (head up): small sizes a0=-20, a1=45, a2=90 (lossless quarter turn); huge a0=-20, a1=30, a2=65, a3=90. Upright small ones are drawn per size, huge is rotated (nearest) from its own drawing and cleaned.\n')
print('ok')
