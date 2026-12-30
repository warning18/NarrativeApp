"""Round 4: sword of light (abstract, light only) and the straight pillar of fire with spiralling ribbons. By hand (the PixelLab tries came back as flat bars)."""
import numpy as np, os, math
from PIL import Image
O='art/handoff/new-skills/'
def sv(a,p): os.makedirs(os.path.dirname(p),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(p)
def hsh(x,y,s=0): return ((x*73856093)^(y*19349663)^(s*83492791))%1000/1000.0
WH=(255,246,224);CR=(231,213,179);GL=(232,193,112);BR=(242,193,78);OR=(222,158,65)
# ---- sword of light 48x144, tip down: hilt (a plain cross of light) at the top, a long tapering blade, loose glowing pixels at the edges
def sword(variant):
    W,H=48,144; a=np.zeros((H,W,4),np.uint8); cx=24; g_y=20
    top=22; tip=141
    bw0=9 if variant=='A' else 7           # half... full width at the guard
    for y in range(top,tip):
        t=(y-top)/float(tip-top)
        w=bw0*(1-t)**0.75                  # tapering to a point
        hw=w/2.0
        for x in range(W):
            d=abs(x+0.5-cx)
            if d<=hw+0.0:
                col=WH if d<hw*0.55 else CR
                a[y,x]=col+(255,)
            elif d<=hw+2.2:
                if hsh(x,y)<0.75: a[y,x]=GL+(255,)
            elif d<=hw+5.0:
                if hsh(x,y,3)<0.10*(1-t)+0.03: a[y,x]=(BR if hsh(x,y,4)<.5 else GL)+(255,)
    # the cross of light: a plain thin bar with a glow
    for x in range(cx-12,cx+12):
        for y,(c,al) in ((g_y,(WH,255)),(g_y+1,(CR,255)),(g_y-1,(GL,255)),(g_y+2,(GL,255))):
            if abs(x-cx)<=11-(1 if y in (g_y-1,g_y+2) else 0): a[y,x]=c+(al,)
    for y in range(g_y-6,g_y+8):                       # the upright of the cross, short
        a[y,cx-1]=WH+(255,);a[y,cx]=WH+(255,)
        if y%2==0: a[y,cx-2]=GL+(255,);a[y,cx+1]=GL+(255,)
    for k in range(40):                                 # loose pixels around the guard
        x=int(cx+round(16*(hsh(k,1,7)-.5)*2)); y=int(g_y+round(10*(hsh(k,2,7)-.5)*2))
        if 0<=x<W and 0<=y<H and a[y,x,3]==0: a[y,x]=(GL if k%2 else BR)+(255,)
    return a
sv(sword('A'),O+'saint_sword/holy_sword_light_A.png'); sv(sword('B'),O+'saint_sword/holy_sword_light_B.png')
# ---- pillar of fire: a straight column (26 wide, clean vertical edges, white-gold core) + two ribbons spiralling round it; 8 frames of a 32-row period (repeats vertically)
PW,PH=40,32; CXC=PW//2; HALF=13
def column_row(y,k):
    row=np.zeros((PW,4),np.uint8)
    for x in range(CXC-HALF,CXC+HALF):
        d=abs(x+0.5-CXC)/HALF                              # 0 centre .. 1 edge
        n=hsh(x,(y+k*4)%PH,9)
        if d>0.92: c=(207,87,60)
        elif d>0.74: c=OR if n>0.2 else (207,87,60)
        elif d>0.5: c=BR if n>0.15 else OR
        elif d>0.28: c=(255,226,150) if n>0.2 else BR
        else: c=WH
        row[x]=c+(255,)
    return row
def ribbons(frame,front):
    lay=np.zeros((PH,PW,4),np.uint8)
    for j in range(2):
        for y in range(PH):
            th=2*math.pi*((y+frame*4)/float(PH))+j*math.pi
            xc=CXC+14.5*math.sin(th); depth=math.cos(th)         # >0 in front
            if (depth>0)!=front: continue
            wth=3.0+2.2*abs(depth)                              # nearer = thicker
            for x in range(PW):
                d=abs(x+0.5-xc)
                if d<wth/2.0+ (0.8 if hsh(x,y,5)<0.5 else 0):
                    c=(207,87,60) if d>wth/2.0-1 else (OR if d>wth/4 else BR)
                    lay[y,x]=c+(255,)
                elif d<wth/2.0+2.5 and hsh(x,y,6)<0.22 and abs(math.cos(th))<0.45:
                    lay[y,x]=(207,87,60,255)                     # flame licks off the ribbon where it turns
    return lay
frames=[]
for k in range(8):
    img=np.zeros((PH,PW,4),np.uint8)
    back=ribbons(k,False); img[back[...,3]>0]=back[back[...,3]>0]
    for y in range(PH):
        row=column_row(y,k); m=row[:,3]>0; img[y][m]=row[m]
    front=ribbons(k,True); img[front[...,3]>0]=front[front[...,3]>0]
    frames.append(img)
sv(np.concatenate(frames,1),O+'pillar_of_fire/pillar_fire_spiral_8f.png')
sv(np.concatenate([np.concatenate([f]*5,0) for f in frames[:4]],1),O+'pillar_of_fire/pillar_fire_spiral_preview_40x160_x4.png')
# burst: the column's bottom enters the burst so their widths match
bst=np.array(Image.open(O+'pillar_of_fire/pillar_fire_base_4f.png').convert('RGBA')); bw=56
out=[]
for k in range(4):
    b=bst[:,k*bw:(k+1)*bw].copy(); canvas=np.zeros_like(b)
    col=frames[(k*2)%8]
    for y in range(0,20):                                 # column rows into the burst's top
        cx0=bw//2-PW//2
        row=col[y]; m=row[:,3]>0
        fade=y>=12 and (y-12)%2==0
        canvas[y,cx0:cx0+PW][m]=row[m]
    m=b[...,3]>0; canvas[m]=b[m]
    out.append(canvas)
sv(np.concatenate(out,1),O+'pillar_of_fire/pillar_fire_base_matched_4f.png')
print('ok')
