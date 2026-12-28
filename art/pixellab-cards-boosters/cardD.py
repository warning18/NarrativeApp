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
    # window 168x144 at x20..188 (centred in 208), y28..172
    rect(a,20,26,188,172,INK); rect(a,22,28,186,170,H('AD7757'))
    rect(a,22,28,186,31,H('C09473')); rect(a,22,28,25,170,H('C09473'))        # light from the top left
    rect(a,22,167,186,170,H('884B2B')); rect(a,183,28,186,170,H('884B2B'))
    # name band
    rect(a,20,176,188,204,INK); rect(a,22,178,186,202,H('2A1F2B')); rect(a,22,178,186,180,H('4D2B32'))
    # text panel: the page keeps the PixelLab parchment, a thin border and a light fill
    rect(a,20,208,188,320,H('884B2B')); rect(a,22,210,186,318,H('E7D5B3')); rect(a,24,212,184,316,H('FFF6E0'))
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
