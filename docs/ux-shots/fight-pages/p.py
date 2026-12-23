from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
A='/home/user/NarrativeApp/assets/'
fd=lambda s: ImageFont.truetype(A+'fonts/IMFellEnglishSC-Regular.ttf',s)
fp=lambda s: ImageFont.truetype(A+'fonts/PixelifySans-Regular.ttf',s,layout_engine=ImageFont.Layout.BASIC)
fs=lambda s: ImageFont.truetype(A+'fonts/Spectral-Regular.ttf',s)
fsi=lambda s: ImageFont.truetype(A+'fonts/Spectral-Italic.ttf',s)
PAPER=(240,232,214);GOLD=(201,162,75);RED=(176,28,36);INK=(10,10,14);GREY=(150,150,160);DARKRED=(70,10,14);PAGE=(8,8,12);BLUE=(110,140,220)
import os
W=720
H=int(os.environ.get('PH','1480'))
YS=(H-96-112)/(1384-112)
def my(y): return H-(1480-y) if y>=1384 else 112+(y-112)*YS
cap=Image.open('/tmp/party/d-start.png').convert('RGB')
BG=Image.open(A+'visuals/tower_ink/fight_band2_scene.png').convert('RGB').resize((720,1280),Image.NEAREST)
DICEBG=Image.open(A+'visuals/tower_ink/fight_band2_dice.png').convert('RGB').resize((720,1280),Image.NEAREST)
def bgcrop(w,h,dark=.3,dy=0,src=None):
    s=src or BG
    y=max(0,min(1280-h,(1280-h)//2+dy)); c=s.crop((0,y,720,y+h)).resize((w,h),Image.NEAREST)
    return Image.blend(c,Image.new('RGB',c.size,(10,10,16)),dark)
def spr(name,h,flip=False,boss=False,folder='fighters'):
    p=A+'visuals/'+('boss_south/' if boss else folder+'/')+name+('.png' if boss else '_idle_west.png')
    im=Image.open(p).convert('RGBA'); im=im.crop(im.getbbox())
    k=h/im.height; im=im.resize((max(1,int(im.width*k)),h),Image.NEAREST)
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im
def hero(h):
    im=Image.open(A+'visuals/heroes/warrior_stand_east.png').convert('RGBA'); im=im.crop(im.getbbox()); k=h/im.height
    return im.resize((int(im.width*k),h),Image.NEAREST)
def poly_mask(poly,erode=0):
    m=Image.new('L',(W,H),0); ImageDraw.Draw(m).polygon(poly,fill=255)
    if erode: m=m.filter(ImageFilter.MinFilter(2*erode+1))
    return m
class Page:
    def __init__(s):
        s.im=Image.new('RGB',(W,H),PAGE); s.im.paste(cap.crop((0,0,W,112)),(0,0))
    def panel(s,poly,draw,g=4):
        poly=[(x,my(y)) for x,y in poly]
        layer=s.im.copy(); layer.paste(Image.new('RGB',(W,H),(14,14,20)),(0,0),poly_mask(poly))
        d=ImageDraw.Draw(layer); bb=poly_mask(poly).getbbox(); draw(layer,d,bb,poly)
        s.im.paste(layer,(0,0),poly_mask(poly,g))
        ring=ImageChops.subtract(poly_mask(poly,g+1),poly_mask(poly,g+4))
        s.im.paste(Image.new('RGB',(W,H),PAPER),(0,0),ring)
def txt(d,xy,t,f,fill=PAPER,anchor='la',shadow=True):
    if shadow: d.text((xy[0]+2,xy[1]+2),t,font=f,fill=(0,0,0),anchor=anchor)
    d.text(xy,t,font=f,fill=fill,anchor=anchor)
def bar(d,x,y,w,h,hp,txt_,prev=None,col=RED,fsz=None):
    d.rectangle((x,y,x+w,y+h),fill=DARKRED,outline=PAPER,width=3)
    d.rectangle((x+3,y+3,x+3+int((w-6)*hp),y+h-3),fill=col)
    if prev:
        x0=x+3+int((w-6)*(hp-prev)); x1=x+3+int((w-6)*hp)
        d.rectangle((x0,y+3,x1,y+h-3),fill=(250,226,214))
    d.text((x+w//2,y+h//2),txt_,font=fp(fsz or h-8),fill=PAPER,anchor='mm',stroke_width=2,stroke_fill=(0,0,0))
def shield(d,x,y,n,s=32):
    d.polygon([(x,y),(x+s,y),(x+s,y+s*0.6),(x+s/2,y+s),(x,y+s*0.6)],outline=BLUE,width=3)
    d.text((x+s+8,y+s//2),str(n),font=fp(26),fill=PAPER,anchor='lm',stroke_width=2,stroke_fill=(0,0,0))
def chip(d,x,y,t,col=GOLD,h=38,f=24):
    w=int(d.textlength(t,font=fp(f)))+22
    d.rectangle((x,y,x+w,y+h),fill=INK,outline=col,width=3); d.text((x+w//2,y+h//2),t,font=fp(f),fill=col,anchor='mm'); return w
def plate(d,x,y,w,name,hp,numtxt,intent=None,sh=0,prev=None,namesz=34,barh=34,w_ink=True):
    ph=namesz+barh+24+(46 if (intent or sh is not None) else 0)
    d.rectangle((x,y,x+w,y+ph),fill=(8,8,12))
    txt(d,(x+14,y+6),name,fd(namesz),shadow=False)
    by=y+namesz+14
    bar(d,x+14,by,w-28,barh,hp,numtxt,prev=prev,fsz=barh-8)
    cy=by+barh+8; cx=x+14
    if intent: cx+=chip(d,cx,cy,intent)+12
    if sh is not None: shield(d,cx,cy+3,sh)
    return ph
def die_cube(d,cx,cy,s=96,held=False,face='3',ghost=False):
    x0,y0=cx-s//2,cy-s//2
    d.rounded_rectangle((x0,y0,x0+s,y0+s),radius=10,fill=(150,142,126) if ghost else (236,224,198),outline=GOLD if held else INK,width=6 if held else 3)
    d.text((cx,cy),'?' if ghost else face,font=fd(int(s*.55)),fill=INK,anchor='mm')
    if held: d.rounded_rectangle((x0-10,y0-10,x0+s+10,y0+s+10),radius=14,outline=GOLD,width=3)
