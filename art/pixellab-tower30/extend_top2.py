"""Bonfire top, second method: the plate's own top 80 rows ping-ponged upward (edges carry on, same grain, no seam), then darkened in 2 flat steps
along slanted lines. python3 extend_top2.py <plate> <out>"""
import sys,numpy as np
from PIL import Image
src,dst=sys.argv[1:3];a=np.array(Image.open(src).convert('RGB'));N=140;H,W=a.shape[:2]
R=int(sys.argv[3]) if len(sys.argv)>3 else 80;top=a[:R];new=np.zeros((N,W,3),np.uint8)
for k in range(N):  # k=0 is the row just above the plate
    j=k%(2*R);r=j if j<R else 2*R-1-j   # mirror 0,1,..79,79,..0
    new[N-1-k]=top[r] if R>4 else top[int(np.random.RandomState(k).randint(0,R))]
ramp=[(32,46,55),(21,29,40),(16,20,31),(9,10,20),(9,10,20)]
def step(c,n):
    c=tuple(int(v) for v in c)
    for _ in range(n):
        if c in ramp: c=ramp[min(ramp.index(c)+1,3)]
    return c
out=new.copy()
for k in range(N):
    y=N-1-k
    for x in range(W):
        t=k+0.12*(x-180)  # slanted thresholds
        n=0 if t<38 else 1 if t<88 else 2
        if n: out[y,x]=step(new[y,x],n)
res=np.vstack([out,a]);Image.fromarray(res).save(dst);print(res.shape)
