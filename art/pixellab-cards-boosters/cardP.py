"""Four style cards v2 on UX-2's boxes, with a real item (Coutelas de bronze, ATQ 2) as a mock-up. PixelLab: borders (genJ.py). By hand: outer shape, framed areas in each style's own ink and colour, side lotus, brush border of the ink card. python3 cardP.py"""
import sys,math; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as ndi
import cardL as L
H=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)]+[255],np.uint8)
R='art/pixellab-cards-boosters/rawC/'; O='art/handoff/card-styles/'
INK=H('090A14'); VEL=H('FFF6E0'); VEL2=H('E7D5B3'); VEL3=H('D7B594')
RECT=(5,5,211,395)
WIN=(28,28,188,232); BAND=(28,238,188,272); PANEL=(28,278,188,372)
def shape(a,r=9,outline=True):
    x0,y0,x1,y1=RECT; h,w=a.shape[:2]; yy,xx=np.mgrid[0:h,0:w]
    ins=(xx>=x0)&(xx<x1)&(yy>=y0)&(yy<y1)
    for cx,cy in ((x0+r,y0+r),(x1-r-1,y0+r),(x0+r,y1-r-1),(x1-r-1,y1-r-1)):
        zone=((xx<x0+r)&(xx<cx)|(xx>x1-r-1)&(xx>cx))&((yy<y0+r)&(yy<cy)|(yy>y1-r-1)&(yy>cy))
        ins&=~(zone&(((xx-cx)**2+(yy-cy)**2)>r*r))
    a[~ins]=0; a[ins&(a[...,3]==0)]=VEL
    if outline: e=ins&~ndi.binary_erosion(ins,iterations=2); a[e]=INK
    return a
def rect(a,b,c,t=1):
    x0,y0,x1,y1=b; a[y0:y0+t,x0:x1]=c; a[y1-t:y1,x0:x1]=c; a[y0:y1,x0:x0+t]=c; a[y0:y1,x1-t:x1]=c
def dry(a,b,c,t=2,seed=1):
    # a hand-ruled line with a few breaks, for the ink card
    rng=np.random.default_rng(seed); x0,y0,x1,y1=b
    for (xa,ya,xb,yb) in ((x0,y0,x1,y0),(x0,y1-t,x1,y1-t),(x0,y0,x0,y1),(x1-t,y0,x1-t,y1)):
        n=max(xb-xa,yb-ya)
        for i in range(n):
            if rng.random()<0.06: continue
            x=xa+(i if xb>xa else 0); y=ya+(i if yb>ya else 0)
            a[y:y+(t if xb>xa else 1),x:x+(1 if xb>xa else t)]=c
def frames(a,style):
    P={'ink':dict(line=INK,acc=H('4D2B32'),band=H('A8B5B2'),bandhi=H('C7CFCC'),win=VEL2,winsh=VEL3),
       'wave':dict(line=H('202E37'),acc=H('3C5E8B'),band=H('73BED3'),bandhi=H('A4DDDB'),win=VEL2,winsh=VEL3),
       'tonga':dict(line=H('4D2B32'),acc=H('7A4841'),band=H('C09473'),bandhi=H('D7B594'),win=VEL2,winsh=VEL3),
       'india':dict(line=H('202E37'),acc=H('A53030'),band=H('E7D5B3'),bandhi=H('FFF6E0'),win=VEL2,winsh=VEL3)}[style]
    line,acc=P['line'],P['acc']
    x0,y0,x1,y1=WIN; a[y0:y1,x0:x1]=P['win']; a[y0+2:y0+5,x0+2:x1-2]=P['winsh']; a[y0+2:y1-2,x0+2:x0+5]=P['winsh']
    if style=='ink': dry(a,WIN,line,3,1); dry(a,(x0+4,y0+4,x1-4,y1-4),acc,1,2)
    else: rect(a,WIN,line,2); rect(a,(x0+3,y0+3,x1-3,y1-3),acc,1)
    x0,y0,x1,y1=BAND; a[y0:y1,x0:x1]=P['band']; a[y0+2:y0+4,x0+2:x1-2]=P['bandhi']
    if style=='ink': dry(a,BAND,line,2,3)
    else: rect(a,BAND,line,2)
    if style=='tonga':   # little triangles at the band's two ends
        for k in range(8): a[y0+4+k:y0+5+k,x0+3:x0+3+(8-k)*2]=H('4D2B32'); a[y0+4+k:y0+5+k,x1-3-(8-k)*2:x1-3]=H('4D2B32')
    if style=='india':   # a lotus dot at each end
        for cx in (x0+14,x1-14): a[y0+14:y0+20,cx-3:cx+3]=H('A53030'); a[y0+12:y0+14,cx-1:cx+1]=H('202E37')
    x0,y0,x1,y1=PANEL; a[y0:y1,x0:x1]=VEL
    if style=='ink': dry(a,PANEL,line,2,5)
    else: rect(a,PANEL,line,2)
    rect(a,(x0+3,y0+3,x1-3,y1-3),acc,1) if style!='ink' else None
    return a
def wave_base():
    s=np.array(Image.open(R+'J_wave_5_s6.png').convert('RGBA'))
    a=np.zeros((400,216,4),np.uint8); a[:]=H('253A5E'); x0,y0,x1,y1=RECT
    top=s[8:31,8:209].copy(); left=s[8:390,8:31].copy(); right=s[8:390,186:209].copy()
    def put(img,x,y):
        h,w=img.shape[:2]; m=img[...,3]>0; sub=a[y:y+h,x:x+w]; sub[m]=img[m]
    put(top,5,5); put(top[::-1],5,372)
    put(left[:390],5,5) if False else None
    put(left[:383],5,5); put(right[:383],188,5)
    put(left[::-1][:383],5,12) if False else None
    # a crest curling in each bottom corner: PixelLab's foam, cut from the big wave
    sw=np.array(Image.open(R+'I_wave_0_s1.png').convert('RGBA'))[30:80,61:154]
    cr=sw[:, :34]; put(cr,6,350); put(cr[:, ::-1],176,350)
    a[:, :, 3]=255; return a
def build():
    out={}
    out['wave']=frames(shape(wave_base()),'wave')
    # ink: vellum card, four brush sweeps overlapping at the corners with dry ends, a small red seal
    a=np.zeros((400,216,4),np.uint8); a[:]=VEL; a[:,:,3]=255
    for t in range(2): pass
    for (pts,seed) in (([(2,16),(60,13),(120,17),(214,12)],1),([(4,386),(70,389),(140,385),(212,390)],2),([(14,2),(11,110),(16,250),(12,398)],3),([(202,0),(205,120),(200,260),(204,396)],4)):
        L.brush(a,pts,6.5,1.5,INK,seed=seed,dry=0.2)
    ink=shape(a,outline=False)
    ink[344:358,191:205]=H('A53030'); ink[346:356,193:203]=H('CF573C'); ink[349:353,196:200]=H('A53030')   # the red seal, in the right margin
    out['ink']=frames(ink,'ink')
    # tonga: triangles pointing out would break the outline; the border is cut by a straight edge
    t=np.array(Image.open(R+'J_tonga_0_s2.png').convert('RGBA')); t[:, :, 3]=np.where(t[...,3]>0,255,255)
    tg=shape(t); out['tonga']=frames(tg,'tonga')
    # india: the lotus and leaf carried along the middle of the two sides
    i=np.array(Image.open(R+'J_india_0_s2.png').convert('RGBA'))
    strip=i[2:24,40:176]            # a piece of the top border (flowers and leaves)
    left=np.rot90(strip,1); right=np.rot90(strip,-1)
    def put(img,x,y):
        h,w=img.shape[:2]; m=img[...,3]>0; sub=i[y:y+h,x:x+w]; sub[m]=img[m]
    put(left[:, :],0,132); put(right[:, :],194,132)
    out['india']=frames(shape(i),'india')
    return out
def mock(a,name='Coutelas de bronze'):
    a=a.copy(); im=Image.fromarray(a)
    sp=Image.open('/tmp/it/assets/icons/items/sword_t2.png').convert('RGBA'); sp=sp.resize((sp.width*4,sp.height*4),Image.NEAREST)
    cx=(WIN[0]+WIN[2])//2; cy=(WIN[1]+WIN[3])//2; im.alpha_composite(sp,(cx-sp.width//2,cy-sp.height//2))
    d=ImageDraw.Draw(im); f=ImageFont.truetype('assets/fonts/Spectral-Medium.ttf',15); f2=ImageFont.truetype('assets/fonts/Spectral-Medium.ttf',34); f3=ImageFont.truetype('assets/fonts/Spectral-Medium.ttf',13)
    w=d.textlength(name,font=f); d.text((108-w/2,247),name,font=f,fill=(9,10,20,255))
    d.text((108-d.textlength('ARME',font=f3)/2,284),'ARME',font=f3,fill=(77,43,50,255))
    d.text((108-d.textlength('2',font=f2)/2,300),'2',font=f2,fill=(9,10,20,255))
    d.text((108-d.textlength('ATQ',font=f3)/2,340),'ATQ',font=f3,fill=(77,43,50,255))
    return np.array(im)
if __name__=='__main__':
    import os; os.makedirs(O,exist_ok=True)
    out=build()
    for k,a in out.items(): Image.fromarray(a).save(O+f'card_{k}_common_216x400_v2.png'); Image.fromarray(mock(a)).save(O+f'card_{k}_common_cutlass_mock_216x400.png')
    stone=(36,44,52,255); B=Image.new('RGBA',(4*440+10,820),stone)
    for i,k in enumerate(('ink','wave','tonga','india')): B.alpha_composite(Image.fromarray(mock(out[k])).resize((432,800),Image.NEAREST),(i*440+6,10))
    B.convert('RGB').save('docs/art/boards/card-styles-common-v2-cutlass.png')
    C=Image.new('RGBA',(4*236+20,430),stone)
    for i,k in enumerate(('ink','wave','tonga','india')): C.alpha_composite(Image.fromarray(mock(out[k])).resize((112,207),Image.LANCZOS).resize((224,414),Image.NEAREST),(i*236+6,8))
    C.convert('RGB').save('docs/art/boards/card-styles-common-v2-112-at-2x.png'); C.convert('RGB').save('/tmp/cp2.png')
    B.convert('RGB').crop((0,0,880,820)).save('/tmp/cp1.png'); B.convert('RGB').crop((880,0,1770,820)).save('/tmp/cp1b.png')
