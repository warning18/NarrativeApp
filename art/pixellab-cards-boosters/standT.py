"""Titan standing draft (still), by hand: the reaching hand/forearm removed, the hanging left arm mirrored onto the right, the middle painted. 0 generations."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import giantT as T_
B=T_.BASE
SEAM=119
def v1(y0=100):
    o=B.copy()
    for y in range(y0,228):
        for x in range(90,180): o[y,x]=B[y,179-x]
    for y in range(36,y0):
        for x in range(SEAM,180): o[y,x]=B[y,179-x]
    return o
INK=(16,12,22,255);T0=(21,16,30,255);T1=(41,45,58,255);T2=(58,66,75,255);T3=(60,69,78,255);T4=(93,118,111,255);T5=(175,194,175,255)
def belt(o):
    from scipy import ndimage as ndi
    o=o.copy()
    body=T_.mask_of(o); inner=ndi.binary_erosion(body,iterations=2)
    sel=np.zeros(body.shape,bool); sel[166:228,40:140]=True; sel&=inner
    # thighs: plain stone with a darker outer side
    for y in range(166,228):
        for x in range(40,140):
            if not sel[y,x]: continue
            d=min(x-40,139-x)
            o[y,x]=T2 if (x*7+y*3)%23 else T3
            if d<12: o[y,x]=T1 if d<6 else T2
            if d==14 and y%9: o[y,x]=T4
            if (x//4+y//4)%9==0: o[y,x]=T3
    # loincloth hanging from the belt: x 62..118 flaring to 54..126, vertical folds
    for y in range(188,228):
        f=(y-188)/40.0; xl=int(round(63-8*f)); xr=179-xl
        for x in range(xl,xr+1):
            if not sel[y,x]: continue
            k=(x-xl+ (y-188)//9)%14
            t=T0 if k<2 else (T1 if k<5 else (T2 if k<10 else (T3 if k<12 else T1)))
            if y>218 and k in (3,4): t=T0
            o[y,x]=t
        for x in (xl,xr):
            if sel[y,x]: o[y,x]=INK
    for (cx,cy,ln) in ((52,200,9),(58,214,7),(128,204,8),(122,216,7)):     # cracks in the thighs
        for i in range(ln):
            xx,yy=cx+i//2*(1 if cx<90 else -1),cy+i
            if sel[yy,xx]: o[yy,xx]=INK
    # the belt: a carved stone band, square ends, notches every 11 px, a knotted root buckle in the middle
    for y in range(173,189):
        for x in range(46,134):
            if not body[y,x]: continue
            if y in (173,188): o[y,x]=INK
            elif y in (174,175): o[y,x]=T4
            elif y in (176,177): o[y,x]=T3
            elif y in (186,187): o[y,x]=T1
            else: o[y,x]=T2
            if (x-46)%11 in (0,1) and 175<=y<=186: o[y,x]=INK
    for y in range(171,191):                 # the buckle: a knotted root, no round ends
        for x in range(81,99):
            if y in (171,190) or x in (81,98): o[y,x]=INK
            else: o[y,x]=T0
    for x in range(83,97):                   # two crossed roots
        for (y0,y1,sl) in ((173,189,1),(173,189,-1)):
            yy=y0+int(round((x-83)*(y1-y0)/13.0)) if sl==1 else y1-int(round((x-83)*(y1-y0)/13.0))
            if 172<=yy<=189: o[yy,x]=T4; o[min(189,yy+1),x]=T2
    for y in range(172,190): o[y,89]=T3; o[y,90]=T3
    return o
if __name__=='__main__':
    o=belt(v1())
    Image.fromarray(np.kron(o[:240],np.ones((2,2,1),np.uint8))[...,:3]).save('/tmp/tstand1.png')
    Image.fromarray(np.kron(o[150:232,30:150],np.ones((6,6,1),np.uint8))[...,:3]).save('/tmp/tstand1z.png')
