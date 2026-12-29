"""Blank Judge standing v3: the robe painted by hand as long vertical folds (4 tones), no copied block."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import standJ2 as S
T=[(24,19,33),(29,24,42),(33,29,50),(41,37,62),(53,62,89)]
def paint(o,B=S.B):
    o=o.copy(); H,W=o.shape[:2]
    folds=[(-35,5),(-24,3),(-14,4),(-5,3),(4,4),(13,3),(23,4),(34,4)]   # (x offset at the top, width of the lit side)
    for y in range(176,257):
        f=min(1.0,(y-176)/24)
        spread=1+(y-176)/120.0
        xl=int(round(63-(y-178)*0.28)); xr=179-xl
        pos=[90+dx*spread+1.2*np.sin(y/23.0+dx) for dx,_ in folds]
        for x in range(xl,xr+1):
            # nearest fold line to the left of x
            best=None
            for p,(dx,w) in zip(pos,folds):
                d=x-p
                if d>=0 and (best is None or d<best[0]): best=(d,w)
            if best is None: t=0
            else:
                d,w=best
                t=4 if d<1 and (y//3)%2==0 else 3 if d<w*.4 else 2 if d<w else 1 if d<w*2.2 else 0
            t=max(0,t-int(round(3*(1-f))))
            o[y,x,:3]=T[min(t,3)]
        # hem: the last rows darker
        if y>248:
            for x in range(xl,xr+1):
                t=[i for i,c in enumerate(T) if tuple(o[y,x,:3])==c][0]; o[y,x,:3]=T[max(0,t-1)]
        # the one chain
        sy=215+((y-215)%36) if y>=215 else 215+((y-178)%36)
        for k in range(4): o[y,88+k]=B[sy,96+k]
    return o
if __name__=='__main__':
    o=paint(S.lifted(S.v2()))
    Image.fromarray(o).save('/tmp/stand_v3.png')
    Image.fromarray(np.kron(o,np.ones((2,2,1),np.uint8))[...,:3]).save('/tmp/stand_v3_2x.png')
