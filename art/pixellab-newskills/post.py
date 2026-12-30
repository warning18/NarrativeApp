"""Post-process the new-skill pieces by hand: flips, crops, hand-drawn small pieces, tile frames. No generation."""
import numpy as np, os
from PIL import Image
R='art/pixellab-newskills/raw/'; O='art/handoff/new-skills/'
def ld(p): return np.array(Image.open(p).convert('RGBA'))
def sv(a,path): os.makedirs(os.path.dirname(path),exist_ok=True); Image.fromarray(a).save(path)
def bbox(a):
    ys,xs=np.nonzero(a[...,3]>0); return xs.min(),xs.max()+1,ys.min(),ys.max()+1
# saint sword: tip down
sw=ld(R+'holy_sword_1/get_image_0.png'); sv(sw[::-1].copy(),O+'saint_sword/holy_sword.png')
# light grave: the blade only, 14x44, a pointed top, a flat base
lg=ld(R+'light_grave_1/get_image_0.png'); x0,x1,y0,y1=bbox(lg)
# blade columns: widest run of rows 12..40
rows=lg[12:40]; cols=np.nonzero((rows[...,3]>0).any(0))[0]; cx=int(round((cols.min()+cols.max())/2))
blade=lg[y0:y0+46, cx-7:cx+7].copy()                      # 14 wide
h=blade.shape[0]; blade=blade[:44] if h>=44 else np.pad(blade,((0,44-h),(0,0),(0,0)))
for y in range(8):                                          # point the top: cut the corners
    cut=(7-y)  if y<7 else 0
    k=max(0,6-y)
    blade[y,:k,3]=0; blade[y,14-k:,3]=0
blade[43:,:,3]=blade[43:,:,3]  # flat base
sv(blade,O+'saint_sword/light_grave.png')
# brush
b=ld(R+'brush_b_s4/get_image_0.png'); x0,x1,y0,y1=bbox(b); cx=(x0+x1)//2
sv(b[:110, max(0,cx-14):max(0,cx-14)+28].copy(),O+'ink_of_death/brush_huge.png')
# ink stroke 120x22
st=ld(R+'ink_stroke_1/get_image_0.png'); ys=np.nonzero((st[...,3]>0).any(1))[0]
t0=min(max(ys.min()-1,0),2); sv(st[t0:t0+22].copy(),O+'ink_of_death/ink_stroke.png')
# hammer huge as is, hammer small: area resample then snap alpha
hh=ld(R+'hammer_huge_1/get_image_0.png')[::-1].copy(); sv(hh,O+'berserkers_hammer/hammer_huge.png')
x0,x1,y0,y1=bbox(hh); crop=Image.fromarray(hh[y0:y1,x0:x1])
sm=crop.resize((13,24),Image.BOX); a=np.array(sm); a[...,3]=np.where(a[...,3]>110,255,0); a=np.pad(a,((0,0),(1,2),(0,0)))
sv(a[:24,:16].copy(),O+'berserkers_hammer/hammer_small_raw.png')
# arrow_fall 8x28, drawn by hand
ink=(9,10,20,255);wood=(173,119,87,255);wd=(122,72,65,255);st_=(163,181,178,255);sd=(87,114,119,255);g1=(117,167,67,255);g2=(70,130,50,255);gh=(168,202,88,255)
ar=np.zeros((28,8,4),np.uint8)
def put(y,x,c): ar[y,x]=c
for y in range(0,7):                                    # fletching: three vanes
    w=[1,2,3,3,3,2,1][y]
    for x in range(4-w,4+w):
        put(y,x,g1 if (x+y)%3 else g2)
    put(y,4-w-1 if 4-w-1>=0 else 0,ink) if False else None
for y in range(0,7):
    xs=np.nonzero(ar[y,:,3])[0]
    if len(xs): put(y,max(0,xs.min()-1),ink) if xs.min()>0 else None; put(y,min(7,xs.max()+1),ink) if xs.max()<7 else None
for y in range(7,23): put(y,3,wood); put(y,4,wd); put(y,2,ink); put(y,5,ink)
for y in (9,10): put(y,3,gh)
for y in range(23,28):                                  # steel head: a diamond ending in a point
    w=[3,3,2,1,0][y-23]
    for x in range(4-w-0,4+w):
        put(y,x,st_ if x<4 else sd)
    if w>0: put(y,max(0,4-w-1),ink); put(y,min(7,4+w),ink)
put(27,3,ink);put(27,4,ink)
for x in range(2,6): put(22,x,ink)
sv(ar,O+'rain_of_arrows/arrow_fall.png')
# pillar mid: a 16-row palindrome tile from the middle of the fire wall (seamless at top/bottom), 4 frames rolled by 4 rows
f=ld(R+'pillar_mid_b_s3/get_image_0.png')
src=f[8:24]                                              # 16 rows of fire
half=src[:8]; tile=np.concatenate([half,half[::-1]],0)   # row 0 == row 15: seamless when stacked
frames=[np.roll(tile,4*k,axis=0) for k in range(4)]
sv(np.concatenate(frames,1),O+'pillar_of_fire/pillar_fire_mid_4f.png')
# pillar base: 4 frames, flicker by hand (columns of the upper flame jump a pixel in a rotating pattern)
pb=ld(R+'pillar_base_1/get_image_0.png'); out=[]
H,W=pb.shape[:2]; flame=(pb[...,3]>0)
for k in range(4):
    fr=pb.copy(); fr[:30]=0
    for x in range(W):
        col=pb[:30,x]
        dy=-1 if (x*3+k*5)%7 in (0,1) else (1 if (x*5+k*3)%9==0 else 0)
        c=np.roll(col,dy,axis=0)
        if dy==-1: c[-1]=0
        fr[:30,x]=c
    out.append(fr)
sv(np.concatenate(out,1),O+'pillar_of_fire/pillar_fire_base_4f.png')
# hammer_small 16x24, head down, by hand
INK=(9,10,20,255);STL=(163,181,178,255);STD=(87,114,119,255);STH=(199,207,204,255);WOOD=(173,119,87,255);WD=(122,72,65,255)
hs=np.zeros((24,16,4),np.uint8)
for y in range(0,15):
    hs[y,6]=INK;hs[y,7]=WOOD;hs[y,8]=WD;hs[y,9]=INK
for y in range(14,22):
    for x in range(1,15): hs[y,x]=STL if y<18 else STD
for x in range(1,15): hs[14,x]=INK; hs[21,x]=INK
for y in range(14,22): hs[y,0]=INK; hs[y,15]=INK
for x in range(2,14): hs[15,x]=STH
for y in (17,19): hs[y,4]=INK; hs[y,11]=INK
hs[22,6:10]=INK; hs[22,7:9]=WD; hs[1,7]=WD
sv(hs,O+'berserkers_hammer/hammer_small.png')
if os.path.exists(O+'berserkers_hammer/hammer_small_raw.png'): os.remove(O+'berserkers_hammer/hammer_small_raw.png')
# light_grave 14x44, by hand: a pointed shaft of light, outline in dark gold, white core
LG=np.zeros((44,14,4),np.uint8)
OUTL=(222,158,65,255);CRM=(231,213,179,255);WH=(255,246,224,255);GLD=(232,193,112,255);BR=(242,193,78,255)
for y in range(0,44):
    w=min(5, 1+y//3)                                   # half width: 1 at the tip growing to 5
    for x in range(7-w,7+w):
        LG[y,x]=GLD if x>=8 else CRM
    LG[y,7-w]=OUTL; LG[y,6+w]=OUTL
    if y>=3:
        LG[y,6:8]=WH
    if y<43 and w<5: pass
LG[0,6:8]=WH; LG[0,6]=OUTL;LG[0,7]=OUTL
for x in range(2,12): LG[43,x]=OUTL if LG[43,x,3] else 0
for y in range(30,44):
    LG[y,2]=(222,158,65,255); LG[y,11]=(222,158,65,255)
sv(LG,O+'saint_sword/light_grave.png')
print('pieces written')
