"""Large parchment card: PixelLab frame and page (D_parchment_common_2_s3), layout slots drawn by code (window 84x72 art px = 168x144, centred, top y=14 art = 28). python3 cardD.py"""
import sys,numpy as np; sys.path.insert(0,'art/pixellab-cards-boosters')
from PIL import Image
from scipy import ndimage as ndi
import tiersC
def H(h): return np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
def rect(a,x0,y0,x1,y1,c): a[y0:y1,x0:x1]=c
def build(src,out):
    a=tiersC.clean(src)
    a[:, :, :]=a
    INK=H('090A14')
    rect(a,18,168,190,210,H('E7D5B3')); rect(a,18,320,190,326,H('E7D5B3'))   # the page between the three slots, plain
    # window 168x144 at x20..188 (centred in 208), y28..172
    rect(a,20,26,188,172,INK); rect(a,22,28,186,170,H('AD7757'))
    rect(a,22,28,186,31,H('C09473')); rect(a,22,28,25,170,H('C09473'))        # light from the top left
    rect(a,22,167,186,170,H('884B2B')); rect(a,183,28,186,170,H('884B2B'))
    # name band
    rect(a,20,176,188,204,INK); rect(a,22,178,186,202,H('2A1F2B')); rect(a,22,178,186,180,H('4D2B32'))
    # text panel: the page keeps the PixelLab parchment, a thin border and a light fill
    rect(a,20,208,188,320,H('884B2B')); rect(a,22,210,186,318,H('E7D5B3')); rect(a,24,212,184,316,H('FFF6E0'))
    # straight outer edge: wood-coloured fill inside a clean rounded rectangle, transparent outside, 2 px ink outline
    X0,Y0,X1,Y1,R=5,5,203,339,6
    yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
    ins=(xx>=X0)&(xx<X1)&(yy>=Y0)&(yy<Y1)
    for cx,cy in ((X0+R,Y0+R),(X1-R-1,Y0+R),(X0+R,Y1-R-1),(X1-R-1,Y1-R-1)):
        zone=((xx<X0+R)&(xx<cx)|(xx>X1-R-1)&(xx>cx))&((yy<Y0+R)&(yy<cy)|(yy>Y1-R-1)&(yy>cy))
        ins&=~(zone&(((xx-cx)**2+(yy-cy)**2)>R*R))
    wood=H('4D2B32'); back=(a[...,3]==0)|((a[...,:3].astype(int).sum(2)>600))|((np.abs(a[...,:3].astype(int)-np.array([57,74,80])).sum(2)<20))
    ring=ins&(xx<X0+14)|ins&(xx>=X1-14)|ins&(yy<Y0+14)|ins&(yy>=Y1-14)
    a[ins&back&ring]=wood
    er=ndi.binary_erosion(ins,iterations=2); edge=ins&~er
    a[edge]=H('090A14'); a[~ins]=0
    Image.fromarray(a).save(out); return a
if __name__=='__main__':
    import os; os.makedirs('art/handoff/card-large-drafts',exist_ok=True)
    a=build('art/pixellab-cards-boosters/rawC/D_parchment_common_2_s3.png','art/handoff/card-large-drafts/card_parchment_common_208x344.png')
    im=Image.fromarray(a); W=Image.new('RGBA',(208*3+315*2+40,sizeh:=516+40),(52,60,76,255))
    W.alpha_composite(im.resize((624,1032),Image.NEAREST).crop((0,0,624,516+0)) if False else im.resize((312,516),Image.NEAREST),(4,4))
    h315=round(344*315/208)
    sm=im.resize((315,h315),Image.LANCZOS); nn=im.resize((315,h315),Image.NEAREST)
    sm.save('art/handoff/card-large-drafts/card_parchment_common_315_smooth.png'); nn.save('art/handoff/card-large-drafts/card_parchment_common_315_nearest.png')
    B=Image.new('RGBA',(208+315*2+40,h315+20),(52,60,76,255)); B.alpha_composite(im,(4,4)); B.alpha_composite(nn,(224,4)); B.alpha_composite(sm,(550,4)); B.convert('RGB').save('docs/art/boards/card-315-test.png')
