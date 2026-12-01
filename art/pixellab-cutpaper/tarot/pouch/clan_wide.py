"""Wider clan pouch banners (40 px cloth), drawn in code, current emblems scaled by whole numbers or the original banner emblems at 1/2. 0 gens.
python3 art/pixellab-cutpaper/tarot/pouch/clan_wide.py"""
import sys,numpy as np
sys.path.insert(0,'art/pixellab-cutpaper/tarot/pouch')
import clan_tones as C
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
P=C.P;CREAM=(231,225,205);CSH=(201,194,166);INK=C.INK;RED=C.RED;REDS=C.REDS
ORDER=['dominion','vigil','compact','mire','crows','penitents']
BOX={'dominion':(33,63,1,52),'vigil':(36,62,16,54),'compact':(35,61,7,51),'mire':(33,58,6,50),'crows':(32,63,8,56),'penitents':(36,59,6,47)}
ROD={'dominion':(20,76,0,5),'vigil':(24,74,6,15),'compact':(20,76,0,5),'mire':(24,68,1,7),'crows':(20,76,6,12),'penitents':(24,76,2,10)}
RED_CLOTH={'crows','penitents'}
CX0,CX1,CY0,CY1,TAIL=28,67,7,51,10
def old_sprite(k):
    a=np.array(Image.open(f'{P}pouch_clan_{k}.png').convert('RGB'))
    x0,x1,y0,y1=BOX[k];fill=np.array(RED if k in RED_CLOTH else INK)
    sub=a[y0+5:y1-8,x0+3:x1-2];diff=~((sub==fill).all(2)|(sub==np.array(REDS)).all(2))
    # keep only what is not wall: wall is cream with mortar in the five tones, so require the pixel to be inside the cloth span
    ys,xs=np.where(diff)
    if not len(xs):return None
    spr=sub[ys.min():ys.max()+1,xs.min():xs.max()+1].copy();m=diff[ys.min():ys.max()+1,xs.min():xs.max()+1]
    return spr,m
def orig_sprite(k):
    b=np.array(Image.open(f'assets/visuals/banners/clan_{k}.png').convert('RGBA')).astype(int)
    lum=b[...,:3].mean(2);sat=b[...,:3].max(2)-b[...,:3].min(2);al=b[...,3]>200
    m=al&((lum>150)|(sat>60));m[:14]=False;m[112:]=False;m[:,:8]=False;m[:,56:]=False
    ys,xs=np.where(m);m=m[ys.min():ys.max()+1,xs.min():xs.max()+1];rg=b[ys.min():ys.max()+1,xs.min():xs.max()+1,:3]
    h2,w2=m.shape[0]//2*2,m.shape[1]//2*2
    mm=m[:h2,:w2].reshape(h2//2,2,w2//2,2).sum((1,3))>=2
    out=np.zeros((h2//2,w2//2,3),int);sat2=(rg[:h2,:w2].max(2)-rg[:h2,:w2].min(2)).reshape(h2//2,2,w2//2,2).mean((1,3))
    lum2=rg[:h2,:w2].mean(2).reshape(h2//2,2,w2//2,2).mean((1,3))
    mainc=C.tone(C.CLAN[k][0] or 0,C.V) if C.CLAN[k][0] is not None else RED
    for y in range(mm.shape[0]):
        for x in range(mm.shape[1]):
            out[y,x]=mainc if sat2[y,x]>60 else (CREAM if lum2[y,x]>200 else CSH)
    return out.astype('uint8'),mm
def erase_old(a,k):
    x0,x1,y0,y1=BOX[k]
    m=np.zeros(a.shape[:2],bool)
    rx0,rx1,ry0,ry1=ROD[k]
    for c in ((INK,),(RED,REDS)):
        pass
    cl=np.zeros(a.shape[:2],bool);cl[y0:y1+1,x0:x1+1]=True
    rod=np.zeros(a.shape[:2],bool);rod[ry0:ry1+1,rx0:rx1+1]=True
    col=(a==np.array(INK)).all(2)|(a==np.array(RED)).all(2)|(a==np.array(REDS)).all(2)
    m=(cl|rod)&col
    # keep old pixels the foot objects own (below the tail zone and outside the box)
    a[ndi.binary_dilation(m,iterations=1)&(cl|rod)&col]=CREAM
    # also clear the emblem cream inside the old cloth box
    a[y0:y1+1,x0:x1+1][(a[y0:y1+1,x0:x1+1]==np.array(CREAM)).all(2)]=CREAM
    return a
def draw(k,spr,touch=True):
    a=np.array(Image.open(f'{P}pouch_clan_{k}.png').convert('RGB'))
    a=erase_old(a,k)
    h=C.CLAN[k][0];main=C.tone(h,C.V) if h is not None else RED;shad=C.tone(h,C.VS) if h is not None else REDS
    red=k in RED_CLOTH and k=='crows'
    F=RED if red else INK
    cloth=np.zeros(a.shape[:2],bool)
    for y in range(CY0,CY1+1):
        t=y-(CY1-TAIL+1)
        for x in range(CX0,CX1+1):
            if t>=0:
                n=t*2;dx=abs(x-(CX0+CX1)/2)
                if dx<n-1:continue
            cloth[y,x]=True
    a[cloth]=F
    if red:a[cloth&(np.arange(a.shape[1])[None,:]>=CX1-4)]=REDS
    # rod and finials
    a[CY0-4:CY0-1,CX0-8:CX1+9]=INK
    fin=main if (touch and h is not None) else INK
    if red:fin=RED
    a[CY0-6:CY0+1,CX0-11:CX0-7]=fin;a[CY0-6:CY0+1,CX1+8:CX1+12]=fin
    # hem
    if touch and h is not None:
        below=np.zeros_like(cloth);below[:-1]=cloth[1:];hem=cloth&~below
        a[hem]=main
        a[CY0-1,CX0:CX1+1]=main
    # emblem
    if spr is not None:
        s_img,m=spr
        w,hh=m.shape[1],m.shape[0]
        s=1
        for t in (3,2):
            if w*t<=CX1-CX0-6 and hh*t<=CY1-TAIL-CY0-4:s=t;break
        mm=np.kron(m,np.ones((s,s),bool));ii=np.kron(s_img,np.ones((s,s,1),s_img.dtype)) if s_img.ndim==3 else None
        ox=(CX0+CX1+1)//2-mm.shape[1]//2;oy=CY0+3+(CY1-TAIL-CY0-4-mm.shape[0])//2
        reg=a[oy:oy+mm.shape[0],ox:ox+mm.shape[1]];reg[mm]=ii[mm]
    return Image.fromarray(a)
def run():
    cur,orig={},{}
    for k in ORDER:
        o=old_sprite(k);cur[k]=draw(k,o)
        orig[k]=draw(k,orig_sprite(k))
    return cur,orig
if __name__=='__main__':
    cur,orig=run()
    B=Image.new('RGB',(6*200+8,4*160+16),'#777');d=ImageDraw.Draw(B)
    for i,k in enumerate(ORDER):
        x=8+i*200
        for j,(l,im) in enumerate((('current',Image.open(f'{P}pouch_clan_{k}_touch.png')),('wider, current emblem',cur[k]),('wider, original emblem',orig[k]))):
            B.paste(im.convert('RGB').resize((192,128),Image.NEAREST),(x,8+j*160+20));d.text((x,8+j*160+4),f'{l} {k}',fill='white')
        cur[k].save(f'{P}../wide/current_{k}.png');orig[k].save(f'{P}../wide/original_{k}.png')
        ob=Image.open(f'assets/visuals/banners/clan_{k}.png').convert('RGBA');bg=Image.new('RGBA',ob.size,(120,120,120,255));bg.alpha_composite(ob)
        B.paste(bg.convert('RGB').resize((64,128),Image.NEAREST),(x,8+3*160+20));d.text((x,8+3*160+4),'banner '+k,fill='white')
    B.save('docs/art/boards/tower-pouch-clans-wide.png')
