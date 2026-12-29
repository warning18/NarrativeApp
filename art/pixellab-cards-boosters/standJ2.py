"""Blank Judge standing, free hand-made v2 (from the present drawing). 0 generations."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
C='/tmp/fp/assets/visuals/colossus/'
B=np.array(Image.open(C+'judge_base.png').convert('RGBA'))
H,W=B.shape[:2]
def lum(p): return int(p[0])*3+int(p[1])*6+int(p[2])
def v2(armsin=4):
    o=B.copy()
    # 1 mirror the right half onto the left from the shoulders down; the hood (x 52..90, y<104) stays original
    for y in range(78,262):
        for x in range(0,90):
            if y<104 and x>=52: continue
            o[y,x]=B[y,179-x]
    # 2 plain robe in the middle: the dominant cloth colour of each band either side, one chain, a centre fold
    from collections import Counter
    def mode(y):
        c=Counter()
        for yy in range(max(0,y-3),min(H,y+4)):
            for x in list(range(54,60))+list(range(121,127)): c[tuple(B[yy,x])]+=1
        return np.array(c.most_common(1)[0][0],np.uint8)
    keep=o.copy()
    for y in range(178,258):
        xl=int(round(63-(y-178)*0.28)); xr=179-xl
        for x in range(xl,xr+1):
            xc=min(122,max(58,x))
            if y<215: o[y,x]=B[162,xc]
            elif x<90: o[y,x]=B[y,max(x,58)] if x>=58 else B[y,58]
            else: o[y,x]=o[y,179-x]
        if y>=215:
            for x in range(81,87): o[y,x]=B[y,88]      # the left chain goes
            for x in range(90,xr+1): o[y,x]=o[y,179-x]   # a centre fold
        sy=215+((y-215)%36) if y>=215 else 215+((y-178)%36)
        for k in range(4): o[y,88+k]=B[sy,96+k]            # one chain
        for x in range(58,xl): o[y,x]=keep[y,57]            # beside the robe: the gap as on the right
        for x in range(xr+1,122): o[y,x]=keep[y,122]
    for y in (214,215):
        for x in range(xl_b:=int(round(63-(214-178)*0.28)),179-xl_b+1): o[y,x]=(32,46,55,255)
    # the left censer made by the mirror: only its own pixels (brass, rope) go, the cloth beside keeps its folds
    from scipy import ndimage as ndi
    reg=np.zeros((H,W),bool)
    for y in range(118,168):
        for x in range(48,80):
            r,g,bb=[int(v) for v in o[y,x,:3]]
            if r>bb+6 and r>=g-2: reg[y,x]=True
    reg=ndi.binary_dilation(reg,iterations=2); reg[:,80:]=False
    for y,x in zip(*np.nonzero(reg)):
        for dx in [d for k in range(1,22) for d in (-k,k)]:
            xx=x+dx
            if 0<=xx<W and not reg[y,xx]: o[y,x]=o[y,xx]; break
    # 3 pendant: only the original one (x>=92); the mirrored one left of it goes
    for y in range(134,152):
        for x in range(80,92):
            r,g,bb=[int(v) for v in o[y,x,:3]]
            if bb>r+14 and bb>60: o[y,x]=o[y,78]
        for x in range(80,92):
            if y>=134 and tuple(o[y,x,:3])==tuple(o[y,78,:3]): pass
    # 4 the pale vertical sliver beside the chest on the left (window light between arm and robe): cloth
    for y in range(128,170):
        for x in range(48,67 if y<153 else 62):
            r,g,b=[int(v) for v in o[y,x,:3]]
            if b>r+25 and b>90: o[y,x]=o[y,62]
    # 5 the ledge as it was: rows from 257 down are the original picture
    o[257:]=B[257:]
    # 6 arms closer to the body: left arm x<56 moves right, right arm x>=124 moves left, easing in and out
    src=o.copy()
    for y in range(110,262):
        w=min(1.0,(y-110)/40)*min(1.0,(262-y)/30)
        d=int(round(armsin*w))
        if d<=0: continue
        for x in range(0,56):                 # left arm -> right
            o[y,min(W-1,x+d)]=src[y,x] if x+d<56+d else o[y,x+d]
        for x in range(d,56): pass
        o[y,0:d]=src[y,0]
        for x in range(W-1,123,-1):           # right arm -> left
            o[y,x-d]=src[y,x]
        o[y,W-d:W]=src[y,W-1]
    for y in range(128,153):
        for x in range(48,67):
            r,g,b=[int(v) for v in o[y,x,:3]]
            if b>r+25 and b>90: o[y,x]=o[y,67]
    return o
def lifted(o,up=3,headup=4):
    import giantJ as G
    G.BASE=o.copy()
    M=G.MASK.copy(); M[:,:90]=G.MASK[:,::-1][:,:90]; G.MASK=M
    G.PLATE=G.plate_of(G.BASE); G.frame_with_chains=lambda fi:G.BASE.copy()
    return G.render(dict(ty=-up,hy=-headup),0)
if __name__=='__main__':
    o=v2()
    o2=lifted(o)
    Image.fromarray(np.kron(o2,np.ones((2,2,1),np.uint8))[...,:3]).save('/tmp/stand_v2_lift.png')
    Image.fromarray(o).convert('RGB').save('/tmp/stand_v2.png')
    Image.fromarray(np.kron(o,np.ones((2,2,1),np.uint8))[...,:3]).save('/tmp/stand_v2_2x.png')
