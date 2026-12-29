"""Banner shroud (tower_banner_shroud): body-only slow breath; plate (arch, ice, stairs, wall) never moves. Snow is weather of the plate: left out here."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
import giantJ as G
C='/tmp/fp/assets/visuals/colossus/'
def rgba(n): return np.array(Image.open(C+n).convert('RGBA'))
BASE=rgba('shroud_base.png'); HEADL=rgba('shroud_head.png')
H,W=320,180
P=[(88,52),(104,54),(114,60),(120,70),(123,80),(127,84),(138,85),(146,89),(151,96),(152,110),(150,120),(160,124),(168,130),(173,140),(174,165),(172,200),(171,222),(166,234),(156,238),(150,232),(146,240),(140,254),(137,262),(137,319),(42,319),(42,262),(40,244),(44,236),(38,236),(26,234),(18,226),(13,212),(12,190),(12,160),(14,140),(22,126),(28,118),(28,100),(30,92),(32,86),(44,84),(54,86),(58,80),(57,70),(62,62),(70,56),(80,53)]
HP=[(88,52),(104,54),(114,60),(120,70),(123,80),(124,102),(56,102),(57,80),(57,70),(62,62),(70,56),(80,53)]
def poly(p):
    im=Image.new('L',(W,H),0); ImageDraw.Draw(im).polygon(p,fill=255); return np.array(im)>0
def pale_in(boxes):
    r=np.zeros((H,W),bool); rgb=BASE[...,:3].astype(int)
    pal=(rgb.sum(2)>=330)&(rgb[...,2]>=rgb[...,0]+10)
    for x0,y0,x1,y1 in boxes: r[y0:y1,x0:x1]=pal[y0:y1,x0:x1]
    return r
PLATE_IN=pale_in([(28,222,52,262),(134,214,152,262),(60,214,116,262),(40,120,64,200),(116,120,140,200)])
MASK=poly(P)&~PLATE_IN
MASK[258:]=False
HEADM=poly(HP)&MASK
if __name__=='__main__':
    o=BASE.copy(); o[~MASK,:3]=(o[~MASK,:3]*.35+np.array([255,0,255])*.65).astype(np.uint8)
    o[HEADM,:3]=(BASE[HEADM,:3]*.55+np.array([0,255,0])*.45).astype(np.uint8)
    Image.fromarray(o).convert('RGB').resize((360,640),Image.NEAREST).save('/tmp/smask.png')
