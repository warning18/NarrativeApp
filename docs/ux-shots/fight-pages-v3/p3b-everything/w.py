import sys, os, math
sys.path.insert(0,'/tmp/wt-shots/docs/ux-shots/fight-pages'); sys.path.insert(0,'/tmp/wt-shots/docs/ux-shots/fight-pages-v2')
from v import *          # p.py (fonts, bar, chip, shield, poly_mask, bgcrop...), HDR, kept_arts_panel, btns
ART='/tmp/art3/art/proposals/'
S740=(H>=1400)
def _load(path,h,crop=1.0,k=None):
    im=Image.open(path).convert('RGBA'); im=im.crop(im.getbbox()); im=im.crop((0,0,im.width,max(1,int(im.height*crop))))
    k=k or h/im.height; return im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.NEAREST)
def foe_spr(n,h): return _load(ART+'foes-south/%s_south.png'%n,h)
def fighter_spr(n,h,crop=1.0): return _load(ART+'clan-fighters/%s_north.png'%n,h,crop)
def hero_spr(h,crop=.72): return _load(A+'visuals/hero_north/warrior.png',h,crop)
FOES=[('street_bandit','Bandit des rues',.76,'42 / 55',6,2),('inquisition_soldier','Soldat de l’Inquisition',.90,'50 / 55',6,0),('harbor_rat','Rat du port',.55,'27 / 49',4,1)]
NATIVE={'street_bandit':45,'inquisition_soldier':46,'harbor_rat':40}
def foe_k(n,fh): return fh/46.0
def foe_img(n,fh):
    p=ART+'foes-south/%s_south.png'%n; im=Image.open(p).convert('RGBA'); im=im.crop(im.getbbox()); k=fh/46.0
    return im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.NEAREST)
def ally_img(fh):
    im=Image.open(ART+'clan-fighters/ashen_penitent_north.png').convert('RGBA'); im=im.crop(im.getbbox()); k=fh/46.0
    return im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.NEAREST)
def hero_img(fh):
    im=Image.open(A+'visuals/hero_north/warrior.png').convert('RGBA'); im=im.crop(im.getbbox()); k=fh/46.0
    return im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.NEAREST)
GOLDB=(236,196,92)
class Canvas:
    def __init__(s):
        s.im=Image.new('RGB',(W,H),PAGE); s.im.paste(cap.crop((0,0,W,112)),(0,0))
    def panel(s,poly,draw,g=4,ring=True):
        m=poly_mask(poly); bb=m.getbbox()
        lay=s.im.copy(); lay.paste(Image.new('RGB',(W,H),(14,14,20)),(0,0),m)
        d=ImageDraw.Draw(lay); draw(lay,d,bb,poly)
        s.im.paste(lay,(0,0),poly_mask(poly,g))
        if ring:
            r=ImageChops.subtract(poly_mask(poly,g+1),poly_mask(poly,g+4)); s.im.paste(Image.new('RGB',(W,H),PAPER),(0,0),r)
def rect(x0,y0,x1,y1): return [(x0,y0),(x1,y0),(x1,y1),(x0,y1)]
def floor(lay,x0,y0,x1,y1,hz):
    """ground under the feet: a stone floor from the horizon down, light edge on top"""
    d=ImageDraw.Draw(lay,'RGBA')
    for y in range(hz,y1):
        t=(y-hz)/max(1,y1-hz); c=(int(44-26*t),int(40-24*t),int(46-26*t),235)
        d.line((x0,y,x1,y),fill=c)
    d.line((x0,hz,x1,hz),fill=(120,108,100,255),width=2)
    for i in range(1,6):
        yy=hz+int((y1-hz)*(i/6)**1.6); d.line((x0,yy,x1,yy),fill=(8,8,12,110),width=2)
def shadow(lay,cx,cy,w,h=16,a=150):
    sh=Image.new('RGBA',lay.size,(0,0,0,0)); ImageDraw.Draw(sh).ellipse((cx-w//2,cy-h//2,cx+w//2,cy+h//2),fill=(0,0,0,a)); lay.paste(sh,(0,0),sh)
def put(lay,img,cx,by):
    lay.paste(img,(int(cx-img.width/2),int(by-img.height)),img)
def ring_at(lay,cx,cy,w=120,h=30,col=GOLDB):
    d=ImageDraw.Draw(lay); d.ellipse((cx-w//2,cy-h//2,cx+w//2,cy+h//2),outline=col,width=5); d.ellipse((cx-w//2+10,cy-h//2+5,cx+w//2-10,cy+h//2-5),outline=col,width=2)
def marker_down(d,cx,y,col=GOLDB,s=18):
    d.polygon([(cx-s,y),(cx+s,y),(cx,y+s*1.2)],fill=col,outline=INK)
def dashed(d,a,b,col=GOLDB,wd=7,dash=24):
    (x0,y0),(x1,y1)=a,b; n=max(1,int(math.hypot(x1-x0,y1-y0)//dash))
    for i in range(n):
        t0=i/n; t1=(i+.55)/n; d.line((x0+(x1-x0)*t0,y0+(y1-y0)*t0,x0+(x1-x0)*t1,y0+(y1-y0)*t1),fill=col,width=wd)
def badge(d,cx,cy,n,on=False,r=17):
    d.ellipse((cx-r,cy-r,cx+r,cy+r),fill=GOLDB if on else (40,40,52),outline=GOLDB if on else GREY,width=3)
    d.text((cx,cy),str(n),font=fp(24),fill=INK if on else PAPER,anchor='mm')
def fitname(d,name,maxw,sz=28):
    f=fd(sz)
    while d.textlength(name,font=f)>maxw and f.size>16: f=fd(f.size-1)
    return f
def hpbar(d,x,y,w,h,hp,num,prev=None,fsz=26,aimed=False):
    bar(d,x,y,w,h,hp,num+('   −8' if prev else ''),prev=prev,fsz=fsz)
    if aimed: d.rectangle((x-6,y-6,x+w+6,y+h+6),outline=GOLDB,width=4)
def calm(lay,x0,y0,x1,y1):
    """a calm dark ground for the dice: flat, a soft light under the die, no wall texture"""
    d=ImageDraw.Draw(lay); d.rectangle((x0,y0,x1,y1),fill=(17,19,28))
    glow=Image.new('RGB',lay.size,(17,19,28)); gd=ImageDraw.Draw(glow)
    cx=(x0+x1)//2; cy=(y0+y1)//2
    for r in range(260,0,-6):
        c=int(17+16*(1-r/260)); gd.ellipse((cx-r*1.6,cy-r*.8,cx+r*1.6,cy+r*.8),fill=(c,c+2,c+12))
    m=Image.new('L',lay.size,0); ImageDraw.Draw(m).rectangle((x0,y0,x1,y1),fill=255)
    lay.paste(glow,(0,0),m)
def die3(d,cx,cy,s,face='3',held=False,ghost=False):
    x0,y0=cx-s//2,cy-s//2; r=max(10,s//8)
    d.rounded_rectangle((x0+6,y0+9,x0+s+6,y0+s+9),radius=r,fill=(4,4,8))
    base=(240,232,208) if not ghost else (150,146,134)
    d.rounded_rectangle((x0,y0,x0+s,y0+s),radius=r,fill=base,outline=INK,width=4)
    d.rounded_rectangle((x0+7,y0+7,x0+s-7,y0+s-7),radius=r-3,outline=(255,250,235) if not ghost else (170,166,154),width=3)
    d.line((x0+r,y0+s-5,x0+s-r,y0+s-5),fill=(190,176,146) if not ghost else (110,106,96),width=5)
    d.text((cx,cy),'?' if ghost else face,font=fd(int(s*.62)),fill=INK,anchor='mm')
    if held: d.rounded_rectangle((x0-12,y0-12,x0+s+12,y0+s+12),radius=r+6,outline=GOLDB,width=5)
HINT={'before':'Lancez les dés du groupe, puis gardez ou relancez.','held':'Glissez le dé sur un ennemi : il frappera pour 8.'}
def hint(d,cx,y,t,maxw,sz=27):
    f=fs(sz)
    while d.textlength(t,font=f)>maxw and f.size>25: f=fs(f.size-1)
    if d.textlength(t,font=f)>maxw:    # two lines rather than smaller than 13 pt
        w=t.split(' '); half=len(w)//2; l1=' '.join(w[:half]); l2=' '.join(w[half:])
        txt(d,(cx,y-17),l1,fs(sz),anchor='mm'); txt(d,(cx,y+17),l2,fs(sz),anchor='mm')
    else: txt(d,(cx,y),t,f,anchor='mm')
def fast(d,x,y):
    d.rounded_rectangle((x,y,x+176,y+46),radius=23,outline=GOLD,width=3,fill=(8,8,12)); d.text((x+88,y+23),'RAPIDE NON',font=fp(22),fill=GOLD,anchor='mm')
def kept_strip(d,bx0,cy,full,sz=64):
    if sz<50: txt(d,(bx0,cy),'Gardés '+('1/1' if full else '0/1'),fd(26),shadow=False,anchor='lm')
    else:
        txt(d,(bx0,cy-14),'Gardés',fd(28),shadow=False,anchor='lm'); txt(d,(bx0,cy+16),'1/1' if full else '0/1',fp(22),fill=GREY,shadow=False,anchor='lm')
    if full:
        die3(d,bx0+160,cy,sz,face='6'); txt(d,(bx0+160+sz//2+16,cy-12),'Frappe 6',fd(28),shadow=False,anchor='lm'); txt(d,(bx0+160+sz//2+16,cy+16),'touchez deux fois : reposer',fsi(22),fill=GREY,shadow=False,anchor='lm')
    else: txt(d,(bx0+130,cy),'Aucun dé gardé',fsi(28),fill=GREY,shadow=False,anchor='lm')
def bottom_buttons(cv,st):
    cv.panel(rect(0,H-96,W,H),btns(st))
def header_strip(lay,d,x0,y0,x1,y1):
    d.rectangle((x0,y0,x1,y0+74),fill=(8,8,12)); lay.paste(HDR,(x0,y0+4))
