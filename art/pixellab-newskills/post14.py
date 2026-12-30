"""Sword half planted + the circle of light on the ground (6 frames, back and front halves), by hand."""
import numpy as np, os, math
from PIL import Image
O='art/handoff/new-skills/saint_sword/'
def sv(a,p): os.makedirs(os.path.dirname(p),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(p)
def hsh(a,b,c=0): return (((int(a)*73856093)^(int(b)*19349663)^(int(c)*83492791))%1000003)/1000003.0
WH=(255,246,224);CR=(231,213,179);GL=(232,193,112);BR=(242,193,78);OR=(222,158,65)
# ---------- sword cut at half its height, lost in light at the cut, with cracks and raised slabs of light at the entry
sw=np.array(Image.open(O+'holy_sword_light_A.png').convert('RGBA'))
ys=np.nonzero((sw[...,3]>0).any(1))[0]; top,bot=ys.min(),ys.max(); half=top+int(round(0.40*(bot-top+1)))-1      # 40% of the sword's height stays visible (guard included), 60% is in the ground
blade=sw[:half+1].copy(); Hh=blade.shape[0]; W=sw.shape[1]
pad=8; out=np.zeros((Hh+pad,W,4),np.uint8); out[:Hh]=blade
cx=W//2
for k in range(14):                                    # the last 14 rows dissolve: dither + widen into light, no flat edge
    y=Hh-14+k; t=k/13.0
    for x in range(W):
        if out[y,x,3] and hsh(x,y,3)<t*0.85: out[y,x]=0
    for dx in range(-3-int(t*4),4+int(t*4)):          # the glow spreads sideways where it enters the ground
        x=cx+dx
        if 0<=x<W and out[y,x,3]==0 and hsh(x,y,5)<0.22+0.35*t: out[y,x]=(GL if abs(dx)>3+t*2 else CR)+(255,)
gy=Hh+3                                                # the ground line (row inside the pad)
for y in range(Hh,Hh+pad):                             # light pooling at the foot
    for dx in range(-16,17):
        x=cx+dx
        if 0<=x<W:
            fall=abs(dx)/16.0
            if y==gy-1 and fall<0.7: out[y,x]=(WH if fall<0.25 else CR)+(255,)
            elif y==gy and fall<0.95 and hsh(x,y,2)<0.9: out[y,x]=(CR if fall<0.5 else GL)+(255,)
            elif y==gy+1 and fall<0.85 and hsh(x,y,4)<0.5: out[y,x]=GL+(255,)
# raised slabs of light (small tilted bright slabs) and cracks
def slab(x,y,w,h,tilt,col=CR):
    for i in range(h):
        for j in range(w):
            xx=x+j+tilt*i; yy=y-i
            if 0<=xx<W and 0<=yy<out.shape[0]: out[yy,xx]=(WH if i==h-1 else col)+(255,)
slab(cx-11,gy,4,4,-1); slab(cx+8,gy,5,5,1); slab(cx-17,gy,3,2,-1,GL); slab(cx+15,gy,3,3,1,GL); slab(cx-6,gy,2,2,0,GL)
for sgn in (-1,1):                                     # cracks along the ground
    for i in range(6):
        x=cx+sgn*(19+i); y=gy+(i%2)
        if 0<=x<W and y<out.shape[0]: out[y,x]=(BR if i%2 else GL)+(255,)
sv(out,O+'holy_sword_half_planted.png'); print('sword',out.shape,'sword full height',bot-top+1,'visible',half-top+1,'ground row (0-based)',gy,'rows below ground row',out.shape[0]-1-gy)
# ---------- the circle of light on the ground: 110x30 ellipse; ring, fainter inner ring, short engraved strokes; 4 growing frames + 2 pulse frames; back half / front half
CW,CH=112,32; CX,CY=CW/2.0-0.5,CH/2.0-0.5; A,B=54.0,14.0
def ellipse_pts(a,b,n=1400):
    for i in range(n):
        th=2*math.pi*i/n; yield th,CX+a*math.cos(th),CY+b*math.sin(th)
def circle(scale,pulse=None,grow_edge=False):
    img=np.zeros((CH,CW,4),np.uint8)
    def put(x,y,c,al=255):
        xi=int(round(x)); yi=int(round(y))
        if 0<=xi<CW and 0<=yi<CH: img[yi,xi]=c+(al,)
    a,b=A*scale,B*scale
    bright=WH if pulse in (None,0) else CR
    glow=GL if pulse in (None,0) else BR
    for th,x,y in ellipse_pts(a,b):
        put(x,y,bright if hsh(round(x),round(y),pulse or 0)>0.12 else glow)
        if grow_edge and hsh(round(x),round(y),8)<0.35: put(x+ (1 if math.cos(th)>0 else -1),y,GL)
    # inner ring, fainter (gold, dithered)
    for th,x,y in ellipse_pts(a*0.72,b*0.72,1000):
        xi,yi=round(x),round(y)
        if ((xi+yi+(pulse or 0))%2==0): put(x,y,GL)
    # engraved marks: short radial strokes between the rings and short arcs (abstract, not a symbol)
    ticks=14
    for k in range(ticks):
        th=2*math.pi*(k+0.5*((k%2)))/ticks+ (0.05 if pulse==1 else 0)
        r0,r1=0.80,0.94 if k%3 else 0.88
        for s in range(5):
            r=r0+(r1-r0)*s/4.0
            put(CX+a*r*math.cos(th),CY+b*r*math.sin(th),OR if k%2 else GL)
    for k in range(4):                                  # short arcs inside the inner ring
        th0=math.pi/2*k+0.4+(0.2 if pulse==1 else 0)
        for s in range(8):
            th=th0+s*0.06; put(CX+a*0.5*math.cos(th),CY+b*0.5*math.sin(th),BR if k%2 else GL)
    return img
frames=[('g0',circle(0.28,grow_edge=True)),('g1',circle(0.52,grow_edge=True)),('g2',circle(0.78,grow_edge=True)),('g3',circle(1.0)),('p0',circle(1.0,pulse=0)),('p1',circle(1.0,pulse=1))]
half_row=CH//2                                         # rows < half_row are behind the foe, rows >= half_row in front
for nm,img in frames:
    back=img.copy(); back[half_row:]=0; front=img.copy(); front[:half_row]=0
    sv(back,O+f'light_circle_{nm}_back.png'); sv(front,O+f'light_circle_{nm}_front.png'); sv(img,O+f'light_circle_{nm}_full.png')
# ---------- check sheet at x2 on a dark floor, the foe standing inside the circle, the sword half planted in the centre
foe=Image.open('/tmp/fp/assets/visuals/foes_front/inquisition_warden_south.png').convert('RGBA')
S=2; cvs=Image.new('RGBA',(CW*S*2+60,230),(24,22,32,255)); fl=Image.new('RGBA',cvs.size,(0,0,0,0))
def paste(im,x,y): cvs.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),(x,y))
for col,(nm,img) in enumerate([frames[3],frames[4]]):
    ox=20+col*(CW*S+20); gy_=170
    paste(Image.fromarray(np.where((np.arange(CH)[:,None,None]<half_row),img,0).astype(np.uint8)),ox,gy_-CH*S//2)
    paste(foe,ox+CW*S//2-foe.width*S//2+30,gy_-foe.height*S+6)
    paste(Image.fromarray(out),ox+CW*S//2-out.shape[1]*S//2-20,gy_-out.shape[0]*S+gy*S//1-gy*S//1+ (CH*S//2-(out.shape[0]-gy)*S)-(CH*S//2)+ (CH*S//2) -0 )
    paste(Image.fromarray(np.where((np.arange(CH)[:,None,None]>=half_row),img,0).astype(np.uint8)),ox,gy_-CH*S//2)
cvs.convert('RGB').save(O+'sword_half_planted_and_circle_check_x2_dark_with_foe.png')
# growth strip
st=Image.new('RGBA',(CW*S*3+40,CH*S*2+30),(24,22,32,255))
for i,(nm,img) in enumerate(frames): st.alpha_composite(Image.fromarray(img).resize((CW*S,CH*S),Image.NEAREST),(10+(i%3)*(CW*S+10),10+(i//3)*(CH*S+10)))
st.convert('RGB').save(O+'light_circle_frames_x2_dark.png')
print('ok')
