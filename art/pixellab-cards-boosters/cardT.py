"""More gestures per style on the same crisp card (v1 stays as it is). PixelLab draws each gesture alone (genK.py); by hand: cutting, recolouring to the style's one or two colours, placing 1:1 behind the item, a light halo round the sprite, the text. python3 cardT.py <ink|wave|tonga>"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as ndi
import cardR as C
H=C.H; INK=C.INK; VEL=C.VEL
R=C.R; ICON='/tmp/it/assets/icons/items/'
def lumv(a): return 0.3*a[...,0]+0.59*a[...,1]+0.11*a[...,2]
def dark_mask(a,th=120): return (lumv(a)<th)&(a[...,3]>0)
def crop_mask(a,m):
    ys,xs=np.where(m); o=a[ys.min():ys.max()+1,xs.min():xs.max()+1].copy(); o[...,3]=np.where(m[ys.min():ys.max()+1,xs.min():xs.max()+1],255,0); return o
def flat(s,col):
    o=s.copy(); m=o[...,3]>0; o[m,:3]=H(col)[:3]; return o
def ramp(s,cols):
    o=s.copy(); m=o[...,3]>0; l=lumv(o); lo,hi=l[m].min(),l[m].max(); r=np.array([H(c)[:3] for c in cols]); idx=np.clip(((l-lo)/max(1,hi-lo)*len(cols)).astype(int),0,len(cols)-1); o[m,:3]=r[idx][m]; return o
def gest(name,col=None,cols=None,th=120,biggest=True):
    a=np.array(Image.open(R+name+'.png').convert('RGBA')); m=dark_mask(a,th)
    lab,n=ndi.label(ndi.binary_dilation(m,iterations=3)); 
    if n>1 and biggest:
        sz=ndi.sum(m,lab,range(1,n+1)); k=1+int(np.argmax(sz)); m=m&(lab==k)
        # keep the nearby specks (splashes): everything dark inside the dilated bbox of the main part
    return crop_mask(a,m)
def flat2(s,brown='AD7757',black='202E37'):
    # no shading, no 3D: every pixel becomes the one earth brown or the one black
    o=s.copy(); m=o[...,3]>0; r=o[...,0].astype(int); b=o[...,2].astype(int); warm=(r>b+25)&(lumv(o)>70)
    o[m&warm,:3]=H(brown)[:3]; o[m&~warm,:3]=H(black)[:3]; return o
def card(sprite,pos,hair='394A50'):
    a=np.zeros((400,216,4),np.uint8); card=C.rr(400,216,6,6,210,394,14); a[card]=VEL
    pic=np.zeros((400,216),bool); pic[52:241]=True
    x0,y0=pos; s=sprite
    for j in range(s.shape[0]):
        for i in range(s.shape[1]):
            if s[j,i,3]:
                x,y=i+x0,j+y0
                if 0<=x<216 and 0<=y<400 and card[y,x] and pic[y,x]: a[y,x]=s[j,i]
    a[card&~ndi.binary_erosion(card,iterations=2)]=INK
    hl=C.rr(400,216,13,13,203,387,9); a[hl&~ndi.binary_erosion(hl,iterations=1)]=H(hair)
    return a
def mock(a,item,name,num,slot,stat,scale=5):
    im=Image.fromarray(a.copy())
    sp=Image.open(item if item.startswith('/') else ICON+item).convert('RGBA'); sp=sp.resize((sp.width*scale,sp.height*scale),Image.NEAREST)
    al=np.array(sp)[...,3]>0; halo=ndi.binary_dilation(al,iterations=3); hl=np.zeros(sp.size[::-1]+(4,),np.uint8); hl[halo]=VEL
    pos=(108-sp.width//2,148-sp.height//2); im.alpha_composite(Image.fromarray(hl),pos); im.alpha_composite(sp,pos)
    d=ImageDraw.Draw(im); M='assets/fonts/Spectral-Medium.ttf'; f=ImageFont.truetype(M,26); f22=ImageFont.truetype(M,22); f2=ImageFont.truetype(M,44); f3=ImageFont.truetype(M,21)
    ink=(43,35,32,255); mute=(85,76,72,255)
    def centred(t,y,font,fill,track=0):
        if track:
            w=sum(d.textlength(c,font=font)+track for c in t)-track; x=108-w/2
            for c in t: d.text((x,y),c,font=font,fill=fill,anchor='ls'); x+=d.textlength(c,font=font)+track
        else: d.text((108,y),t,font=font,fill=fill,anchor='ms')
    centred(slot,43,f3,mute,2)
    if d.textlength(name,font=f)<=168: centred(name,278,f,ink)
    else: p=name.split(' '); k=len(p)//2 if len(p)>2 else 1; centred(' '.join(p[:k]),270,f22,ink); centred(' '.join(p[k:]),296,f22,ink)
    d.line((84,314,132,314),fill=(120,110,104,255),width=2); centred(num,350,f2,ink); centred(stat,369,f3,mute,1.5)       # a little more air above the hairline (y387): number 350, stat 372
    return np.array(im)
def board(path,cards,scale2=True):
    stone=(36,44,52,255); n=len(cards); B=Image.new('RGBA',(n*440+10,820),stone)
    for i,a in enumerate(cards): B.alpha_composite(Image.fromarray(a).resize((432,800),Image.NEAREST),(i*440+6,10))
    B.convert('RGB').save(path)
