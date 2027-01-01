"""Auto-Crossbow v2 (64 px): remove the top bolt, re-space the other two about the bow. Same layers logic as described in art/handoff/people-faces/README."""
from PIL import Image
import numpy as np
P='art/handoff/people-faces/'
a=np.array(Image.open(P+'64/ranger_goblin_arrows_2.png').convert('RGBA'))
H,W=a.shape[:2]
F=(190,119,43)
def fc(y):
    xs=[x for x in range(28,50) if tuple(a[y,x,:3])==F and a[y,x,3]]
    return min(xs)
# bow centre column per row
c={}
known={16:33,18:36,19:37,20:38,23:40,24:40,25:41,26:41,35:41,36:41,37:40,38:40,41:38}
ys=sorted(known);
for y in range(13,49):
    c[y]=float(np.interp(y,ys,[known[k] for k in ys]))
def win(y): 
    cc=int(round(c[y])); return cc-3,cc+3   # x0..x1 inclusive (7 wide)
bow=np.zeros_like(a)
bands=[(19,24),(26,34),(37,42)]
inband=lambda y:any(lo<=y<=hi for lo,hi in bands)
for y in range(H):
    if not inband(y): bow[y]=a[y]
    elif y in (26,27,34):   # mid-band rows outside the shaft: bow only in the window
        x0,x1=win(y);bow[y,x0:x1+1]=a[y,x0:x1+1]
    else:
        x0,x1=win(y);bow[y,x0:x1+1]=a[y,x0:x1+1]
# rows whose window was hidden by a shaft: rebuild from a visible neighbour, shifted
def copyrow(dst,src,dx):
    x0,x1=win(dst);xs0,xs1=win(src)
    bow[dst,x0:x1+1]=a[src,xs0:xs1+1] if dx==0 else np.roll(a[src],dx,axis=0)[xs0:xs1+1] if False else a[src,xs0:xs1+1]
for dst,src in [(21,20),(22,23),(39,38),(40,41)]: copyrow(dst,src,0)
# middle rows 28-33: bow motif of row 27 / 34 (ABFFBA), window 39..44
x0,x1=win(27)
mot27=a[27,x0:x1+1].copy();mot35=a[35,win(35)[0]:win(35)[1]+1].copy()
for y in range(28,34):
    xa,xb=win(y);bow[y,xa:xb+1]=mot35
# bolt layers
def layer(lo,hi,over_rows=()):
    L=np.zeros_like(a)
    for y in range(lo,hi+1):
        x0,x1=win(y)
        for x in range(W):
            if a[y,x,3]==0: continue
            if x<x0 or x>x1 or (y in over_rows): L[y,x]=a[y,x]
    return L
mid=layer(26,34,over_rows=range(28,34))
bot=layer(37,42)
import sys
dy_mid,dy_bot=int(sys.argv[1]),int(sys.argv[2])
out=bow.copy()
def shift(L,dy): return np.roll(L,dy,axis=0)
def over(base,L):
    m=L[...,3]>0;base[m]=L[m]
def under(base,L):
    m=(L[...,3]>0)&(base[...,3]==0);base[m]=L[m]
under(out,shift(bot,dy_bot))
over(out,shift(mid,dy_mid))
Image.fromarray(out).save('/tmp/trs/x2_64.png')
c4=Image.new('RGBA',(3*70,64),(40,40,40,255))
for k,im in enumerate([Image.fromarray(a),Image.fromarray(bow),Image.fromarray(out)]): c4.paste(im,(k*70,0),im)
c4.resize((840,256),Image.NEAREST).save('/tmp/trs/x2_cmp.png')
