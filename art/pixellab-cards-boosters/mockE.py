"""Four card directions: PixelLab 216x400 bases + a picture window drawn by code (to show intent). python3 mockE.py"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
R='art/pixellab-cards-boosters/rawC/'
BG=np.array(Image.open('/tmp/c519/assets/visuals/tower_cards/card_bg_gear.png').convert('RGBA'))[10:54,10:86]
def ground(w,h):
    g=np.kron(BG,np.ones((2,2,1),np.uint8)); g=np.concatenate([g,g[::-1]]*4,axis=0); g=np.concatenate([g,g[:,::-1]]*4,axis=1); return g[:h,:w]
def window(a,x0,y0,x1,y1,rim,uneven=False,seed=3):
    rng=np.random.default_rng(seed); m=np.zeros(a.shape[:2],bool); m[y0:y1,x0:x1]=True
    if uneven:
        def jit(n):
            v=np.zeros(n,int);i=0
            while i<n: l=int(rng.integers(4,9)); v[i:i+l]=int(rng.integers(-2,3)); i+=l
            return v
        t,b,l_,r_=jit(x1-x0),jit(x1-x0),jit(y1-y0),jit(y1-y0)
        m[:]=False
        for j,x in enumerate(range(x0,x1)): m[y0+max(0,t[j]):y1+min(0,b[j]),x]=True
        for j,y in enumerate(range(y0,y1)): m[y,x0:x0+max(0,l_[j]+1)]=False; m[y,x1-max(0,r_[j]+1):x1]=False
    g=ground(x1-x0,y1-y0)
    ys,xs=np.where(m)
    for y,x in zip(ys,xs): a[y,x]=g[y-y0,x-x0]
    inner=ndi.binary_erosion(m,iterations=2); a[m&~inner]=H('090A14')
    ring=ndi.binary_dilation(m,iterations=3)&~ndi.binary_dilation(m,iterations=1); a[ring]=rim
    return a
def mock(k):
    a=np.array(Image.open(R+{'A':'E_A_1_s2','B':'E_B_0_s1','C':'E_C_1_s2','D':'E_D_1_s2'}[k]+'.png').convert('RGBA'))
    if k=='A': a=window(a,24,32,192,252,H('394A50'))
    if k=='B': a=window(a,36,46,180,246,H('884B2B'),uneven=True)
    if k=='C': a=window(a,30,150,186,300,H('E7D5B3'))
    if k=='D': a=window(a,26,28,190,248,H('577277'))
    return a
if __name__=='__main__':
    for kind,name in (('raw',lambda k:{'A':'E_A_1_s2','B':'E_B_0_s1','C':'E_C_1_s2','D':'E_D_1_s2'}[k]),('mock',None)):
        B=Image.new('RGBA',(4*440,820),(52,60,76,255))
        for i,k in enumerate('ABCD'):
            im=Image.open(R+name(k)+'.png').convert('RGBA') if name else Image.fromarray(mock(k))
            B.alpha_composite(im.resize((432,800),Image.NEAREST),(i*440+4,4))
        B.convert('RGB').save(f'docs/art/boards/card-directions-{kind}.png')
