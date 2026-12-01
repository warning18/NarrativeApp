"""Recolour the cloth of the six clan pouch emblems to the clan colour, tuned to sit with the cut-paper red (0 gens).
python3 art/pixellab-cutpaper/tarot/pouch/clan_tones.py"""
import colorsys,numpy as np
from PIL import Image
from scipy import ndimage as ndi
P='art/pixellab-cutpaper/tarot/pouch/clans/'
RED=(165,48,48);REDS=(117,36,56);INK=(9,10,20)
# clan: (hue deg, source cloth colour(s))
# clan: (hue deg or None, cloth colours, (x0, x1, y0, y1) box of the cloth, without the rod)
CLAN={'dominion':(215,[INK],(35,62,8,46)),'vigil':(188,[INK],(36,62,16,54)),'compact':(22,[INK],(36,63,16,54)),'mire':(105,[INK],(35,63,16,56)),'crows':(None,[RED,REDS],None),'penitents':(42,[RED,REDS],(0,96,10,64))}
S,V,VS=0.58,0.62,0.42
def tone(h,v):
    return tuple(round(c*255) for c in colorsys.hsv_to_rgb(h/360,S,v))
def run():
    out={}
    for k,(h,src,box) in CLAN.items():
        im=Image.open(f'{P}pouch_clan_{k}.png').convert('RGB');a=np.array(im)
        if h is None:out[k]=(im,None,None);continue
        main,shad=tone(h,V),tone(h,VS)
        m=np.zeros(a.shape[:2],bool)
        for c in src:m|=(a==np.array(c)).all(2)
        x0,x1,y0,y1=box;bm=np.zeros_like(m);bm[y0:y1+1,x0:x1+1]=True;m&=bm
        lab,n=ndi.label(m);sizes=ndi.sum(m,lab,range(1,n+1));comp=lab==(1+int(np.argmax(sizes)))
        if k=='penitents':comp=m  # the red cloth plus the candle: keep the candle red below
        ys,xs=np.where(comp)
        o=a.copy();o[comp]=main
        cut=xs.min()+round((xs.max()-xs.min())*0.78);sh=comp.copy();sh[:,:cut]=False;o[sh]=shad
        out[k]=(Image.fromarray(o),main,shad)
    return out
if __name__=='__main__':
    for k,(im,m,s) in run().items():
        im.save(f'{P}pouch_clan_{k}_tone.png');print(k,m,s)
