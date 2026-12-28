"""216x400 layout version of the parchment page, by hand from the 208x344 PixelLab card (0 gens, a placeholder until the final is generated at this size): 56 rows and 8 columns of plain page/wood copied in, UX-2's boxes. python3 cardF.py"""
import sys,numpy as np; sys.path.insert(0,'art/pixellab-cards-boosters')
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
def build():
    a=np.array(Image.open('art/pixellab-cards-boosters/rawC/D_parchment_common_2_s3.png').convert('RGBA'))
    # 56 rows: the block y150..206 copied in at y206 (plain page and wood grain repeat)
    a=np.concatenate([a[:206],a[150:206],a[206:]],axis=0)
    # 8 columns: the block x96..104 copied in at x104
    a=np.concatenate([a[:,:104],a[:,96:104],a[:,104:]],axis=1)
    PAGE=H('FFF6E0')
    line=a[41:44,46:170].copy()
    for y in range(47,361): a[y,29:47]=a[y,60]; a[y,170:187]=a[y,150]
    # picture window x36..180, y56..216, uneven ink edge, card_bg_gear doubled
    from scipy import ndimage as ndi
    X0,Y0,X1,Y1=36,56,180,216; rng=np.random.default_rng(7)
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
    bg=np.array(Image.open('/tmp/c519/assets/visuals/tower_cards/card_bg_gear.png').convert('RGBA'))[10:54,10:86]
    bg=np.kron(bg,np.ones((2,2,1),np.uint8)); bg=np.concatenate([bg,bg[::-1],bg],axis=0)[:160]; bgx=np.concatenate([bg,bg[:,::-1]],axis=1)[:,:144]
    inner=ndi.binary_erosion(m,iterations=2)
    for y in range(Y0-2,Y1+2):
        for x in range(X0-2,X1+2):
            if m[y,x]: a[y,x]=bgx[min(y-Y0,bgx.shape[0]-1),x-X0]
    a[m&~inner]=H('090A14'); lip=ndi.binary_dilation(m,iterations=1)&~m; a[lip]=H('C09473')
    a[274:277,46:170]=line
    A0,B0,A1,B1,R=5,5,211,395,6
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
    a=build(); im=Image.fromarray(a); D='art/handoff/card-large-drafts/'; print(a.shape)
    im.save(D+'card_parchment_page_216x400_layout.png')
    b=Image.new('RGBA',(2*660,1220),(52,60,76,255)); b.alpha_composite(im.resize((648,1200),Image.NEAREST),(6,6))
    o=im.resize((648,1200),Image.NEAREST); d=ImageDraw.Draw(o)
    for (x0,y0,x1,y1,c) in ((36,56,180,216,'red'),(30,222,186,270,'cyan'),(30,274,186,277,'yellow'),(30,282,186,358,'lime'),(70,14,146,28,'magenta')): d.rectangle((x0*3,y0*3,x1*3,y1*3),outline=c,width=2)
    b.alpha_composite(o,(666,6)); b.convert('RGB').save('docs/art/boards/card-216x400-layout.png')
