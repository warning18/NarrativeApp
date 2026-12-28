"""Parchment B by hand, no boxes: page and rolled ends kept, rails cleaned, a picture window on card_bg_gear with an uneven painted edge, an ink line copied from PixelLab's own scroll pixels, straight transparent outer edge. python3 cardE.py"""
import sys,numpy as np; sys.path.insert(0,'art/pixellab-cards-boosters')
from PIL import Image
from scipy import ndimage as ndi
import tiersC
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
def build(window_bg='/tmp/c519/assets/visuals/tower_cards/card_bg_gear.png'):
    a=np.array(Image.open('art/pixellab-cards-boosters/rawC/D_parchment_common_2_s3.png').convert('RGBA'))
    PAGE=H('FFF6E0')
    # side strips: the fake letters go, the page runs to the gold edge
    for y in range(47,305): a[y,29:43]=a[y,44]; a[y,164:179]=a[y,163]
    # the ink line: pixel rows 41..43 of the top roll's lower shade, copied
    line=a[41:44,46:162].copy()
    # picture window: 140x120, uneven painted edge
    X0,Y0,X1,Y1=34,58,174,178; rng=np.random.default_rng(7)
    def jit(n,amp):
        v=np.zeros(n,int); i=0
        while i<n: l=int(rng.integers(4,9)); v[i:i+l]=int(rng.integers(-amp,amp+1)); i+=l
        return v
    top,bot,lef,rig=jit(X1-X0,2),jit(X1-X0,2),jit(Y1-Y0,2),jit(Y1-Y0,2)
    m=np.zeros(a.shape[:2],bool)
    for j,x in enumerate(range(X0,X1)): m[Y0+max(0,top[j]):Y1+min(0,bot[j]),x]=True
    cut=np.zeros_like(m)
    for j,y in enumerate(range(Y0,Y1)): cut[y,X0:X0+max(0,lef[j]+1)]=True; cut[y,X1-max(0,rig[j]+1):X1]=True
    m&=~cut
    bg=Image.open(window_bg).convert('RGBA'); bg=bg.resize((bg.width*2,bg.height*2),Image.NEAREST); b=np.array(bg)
    bh,bw=b.shape[:2]; oy,ox=(bh-(Y1-Y0))//2,(bw-(X1-X0))//2
    inner=ndi.binary_erosion(m,iterations=2)
    for y in range(Y0-2,Y1+2):
        for x in range(X0-2,X1+2):
            if m[y,x]:
                by,bx=y-Y0+oy,x-X0+ox
                a[y,x]=b[by,bx] if 0<=by<bh and 0<=bx<bw else H('AD7757')
    a[m&~inner]=H('090A14')
    # a thin tan lip outside the ink, uneven
    lip=ndi.binary_dilation(m,iterations=1)&~m; a[lip]=H('C09473')
    # the ink line between the name and the text
    a[209:212,46:162]=line
    # straight transparent outer edge, 2 px ink outline
    A0,B0,A1,B1,R=5,5,203,339,6
    yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
    ins=(xx>=A0)&(xx<A1)&(yy>=B0)&(yy<B1)
    for cx,cy in ((A0+R,B0+R),(A1-R-1,B0+R),(A0+R,B1-R-1),(A1-R-1,B1-R-1)):
        zone=((xx<A0+R)&(xx<cx)|(xx>A1-R-1)&(xx>cx))&((yy<B0+R)&(yy<cy)|(yy>B1-R-1)&(yy>cy))
        ins&=~(zone&(((xx-cx)**2+(yy-cy)**2)>R*R))
    wood=H('4D2B32'); fr=(a[...,:3].astype(int).sum(2)>600)|(np.abs(a[...,:3].astype(int)-np.array([57,74,80])).sum(2)<20)|(np.abs(a[...,:3].astype(int)-np.array([129,151,150])).sum(2)<20)
    ring=ins&((xx<A0+14)|(xx>=A1-14)|(yy<B0+14)|(yy>=B1-14))
    a[ins&fr&ring]=wood
    edge=ins&~ndi.binary_erosion(ins,iterations=2); a[edge]=H('090A14'); a[~ins]=0
    return a
if __name__=='__main__':
    a=build(); im=Image.fromarray(a); D='art/handoff/card-large-drafts/'
    im.save(D+'card_parchment_page_208x344.png')
    h=round(344*315/208); im.resize((315,h),Image.LANCZOS).save(D+'card_parchment_page_315_smooth.png'); im.resize((315,h),Image.NEAREST).save(D+'card_parchment_page_315_nearest.png')
    b=Image.new('RGBA',(640,1040),(52,60,76,255)); b.alpha_composite(im.resize((624,1032),Image.NEAREST),(8,4)); b.convert('RGB').save('/tmp/ce.png')
