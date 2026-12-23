from PIL import Image, ImageDraw, ImageFont
import sys
A='/home/user/NarrativeApp/assets/'
fd=lambda s: ImageFont.truetype(A+'fonts/IMFellEnglishSC-Regular.ttf',s)
fp=lambda s: ImageFont.truetype(A+'fonts/PixelifySans-Regular.ttf',s)
PAPER=(240,232,214);GOLD=(201,162,75);RED=(176,28,36);INK=(10,10,14);GREY=(150,150,160);BLUE=(80,110,190)
W=720
cap740=Image.open('/tmp/party/d-start.png').convert('RGB')    # real 360x740 capture (1456 tall)
cap640=Image.open('/tmp/party/c-start.png').convert('RGB')    # real 360x640 capture (1256 tall)
def spr(name,h,flip=False,boss=False):
    p=A+('visuals/boss_south/' if boss else 'visuals/fighters/')+name+('.png' if boss else '_idle_west.png')
    im=Image.open(p).convert('RGBA'); bb=im.getbbox(); im=im.crop(bb)
    k=max(1,round(h/im.height)); im=im.resize((im.width*k,im.height*k),Image.NEAREST)
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im
def hero(h):
    im=Image.open(A+'visuals/heroes/warrior_stand_east.png').convert('RGBA'); im=im.crop(im.getbbox())
    k=max(1,round(h/im.height)); return im.resize((im.width*k,im.height*k),Image.NEAREST)
FOES={'thug':('axe_soldier','Voyou',False),'bandit':('street_bandit','Bandit',False),'aux':('inquisition_soldier_03','Auxiliaire',False),'boss':('dock_overseer','Contremaître Renn',True)}
def pasteb(im,s,x,y): im.paste(s,(int(x),int(y)),s)
def bar(d,x,y,w,hp,col=RED,h=14,txt=None,prev=None):
    d.rectangle((x,y,x+w,y+h),fill=(60,10,14),outline=PAPER,width=2)
    d.rectangle((x+2,y+2,x+2+int((w-4)*hp),y+h-2),fill=col)
    if prev: d.rectangle((x+2+int((w-4)*(hp-prev)),y+2,x+2+int((w-4)*hp),y+h-2),fill=(240,200,200))
    if txt: d.text((x+w//2,y+h//2),txt,font=fp(h-2),fill=PAPER,anchor='mm')
def chip(d,x,y,t,col=PAPER,w=None,h=28):
    w=w or int(d.textlength(t,font=fp(18)))+14
    d.rectangle((x,y,x+w,y+h),fill=INK,outline=col,width=2); d.text((x+w//2,y+h//2),t,font=fp(18),fill=col,anchor='mm'); return w
def intent(d,x,y):
    chip(d,x,y,'ATQ 6',GOLD,h=26)
def die_tile(d,x,y,s=30):
    d.rectangle((x,y,x+s,y+s),fill=(40,40,52),outline=GREY,width=2)
    d.polygon([(x+s//2,y+5),(x+s-6,y+s-6),(x+6,y+s-6)],fill=(120,30,30),outline=PAPER)
def phone(scene_fn,case,h640=False):
    base=cap640 if h640 else cap740
    top=205; bot=700 if h640 else 815
    im=base.copy(); d=ImageDraw.Draw(im)
    # keep the real title band (0..112); redraw the header row compactly (one row)
    d.rectangle((0,112,W,top),fill=(14,14,20))
    d.text((24,150),'Objectif 0/3',font=fp(22),fill=GREY,anchor='lm')
    chip(d,150,134,'Terrain · Météo',GREY,h=32)
    d.rectangle((W-100,134,W-36,166),fill=INK,outline=PAPER,width=2); d.polygon([(W-80,142),(W-52,148),(W-80,156)],fill=PAPER); d.line((W-80,142,W-80,160),fill=PAPER,width=2)
    d.rectangle((0,top,W,bot),fill=(14,14,20))
    scene_fn(im,case,top,bot,h640)
    return im
BG=Image.open(A+'visuals/tower_ink/fight_band2_scene.png').convert('RGB').resize((720,1280),Image.NEAREST)
def bgcrop(w,h,dark=.35):
    y=max(0,(1280-h)//2-40); c=BG.crop((0,y,720,y+h)).resize((w,h),Image.NEAREST)
    return Image.blend(c,Image.new('RGB',c.size,(14,14,20)),dark)
def stairs(im,y0,y1):
    im.paste(bgcrop(W-40,y1-y0),(20,y0))
def frame(d,x0,y0,x1,y1,slant=16,col=PAPER,w=4):
    d.polygon([(x0+slant,y0),(x1,y0),(x1-slant,y1),(x0,y1)],outline=col,width=w)
