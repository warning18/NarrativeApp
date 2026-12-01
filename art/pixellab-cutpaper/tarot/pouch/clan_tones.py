"""Recolour the cloth of the six clan pouch emblems to the clan colour, tuned to sit with the cut-paper red (0 gens).
python3 art/pixellab-cutpaper/tarot/pouch/clan_tones.py"""
import colorsys,numpy as np
from PIL import Image
from scipy import ndimage as ndi
P='art/pixellab-cutpaper/tarot/pouch/clans/'
RED=(165,48,48);REDS=(117,36,56);INK=(9,10,20)
# clan: (hue deg, source cloth colour(s))
# clan: (hue deg or None, cloth colours, (x0, x1, y0, y1) box of the cloth, without the rod)
CLAN={'dominion':(215,[INK],(33,63,1,52)),'vigil':(188,[INK],(36,62,16,54)),'compact':(22,[INK],(35,61,7,51)),'mire':(105,[INK],(33,58,6,50)),'crows':(None,[RED,REDS],None),'penitents':(42,[RED,REDS],(0,96,10,64))}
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

# --- touches version: the cloth stays dark, the clan colour only on the hem, the rod ends and the trim (0 gens) ---
ROD={'dominion':(20,76,0,5),'vigil':(24,74,6,15),'compact':(20,76,0,5),'mire':(24,68,1,7),'penitents':(24,76,2,10)}
def touches():
    out={}
    for k,(h,src,box) in CLAN.items():
        im=Image.open(f'{P}pouch_clan_{k}.png').convert('RGB');a=np.array(im)
        if h is None:out[k]=im;continue
        main,shad=tone(h,V),tone(h,VS)
        x0,x1,y0,y1=box
        m=np.zeros(a.shape[:2],bool)
        for c in src:m|=(a==np.array(c)).all(2)
        bm=np.zeros_like(m);bm[y0:y1+1,x0:x1+1]=True;m&=bm
        if k!='penitents':
            lab,n=ndi.label(m);sizes=ndi.sum(m,lab,range(1,n+1));comp=lab==(1+int(np.argmax(sizes)))
        else:
            comp=m;a[m&(a==np.array(RED)).all(2)]=INK;a[m&(a==np.array(REDS)).all(2)]=INK   # red cloth -> dark cloth
        o=a.copy()
        # hem: the cloth pixels with no cloth pixel below them
        below=np.zeros_like(comp);below[:-1]=comp[1:]
        hem=comp&~below
        # also the side edges of the swallowtail: pixels with no cloth pixel at left or right in the lower third
        ys,xs=np.where(comp);low=ys>ys.min()+(ys.max()-ys.min())*0.55
        o[hem]=main
        # rod ends: the first/last 5 columns of the dark rod strip
        rx0,rx1,ry0,ry1=ROD[k]
        rod=np.zeros_like(comp);rod[ry0:ry1+1,rx0:rx1+1]=True;rod&=(a==np.array(INK)).all(2)
        rc=np.where(rod.any(0))[0]
        if len(rc):
            left=rod.copy();left[:,rc.min()+5:]=False;right=rod.copy();right[:,:rc.max()-4]=False;o[left|right]=main
        if k=='penitents':
            hb=np.zeros_like(comp);hb[2:16,24:77]=True;o[hb&(a==np.array(RED)).all(2)]=main;o[hb&(a==np.array(REDS)).all(2)]=shad
        rb=np.zeros_like(comp);rb[ry0:ry1+1,rx0:rx1+1]=True
        if k in ('mire','compact'):o[rb&(a==np.array(RED)).all(2)]=main;o[rb&(a==np.array(REDS)).all(2)]=shad
        # the red trim of compact: clan copper
        if k=='compact_old':
            tb=np.zeros_like(comp);tb[8:60,28:72]=True
            o[tb&(a==np.array(RED)).all(2)]=main;o[tb&(a==np.array(REDS)).all(2)]=shad
        out[k]=Image.fromarray(o)
    return out
