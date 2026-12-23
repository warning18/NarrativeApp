from PIL import Image, ImageDraw, ImageFont, ImageEnhance
A='/home/user/NarrativeApp/assets/'
fd=lambda s: ImageFont.truetype(A+'fonts/IMFellEnglishSC-Regular.ttf',s)
fp=lambda s: ImageFont.truetype(A+'fonts/PixelifySans-Regular.ttf',s,layout_engine=ImageFont.Layout.BASIC)
fs=lambda s: ImageFont.truetype(A+'fonts/Spectral-Regular.ttf',s)
fsi=lambda s: ImageFont.truetype(A+'fonts/Spectral-Italic.ttf',s)
PAPER=(240,232,214);GOLD=(201,162,75);RED=(176,28,36);GREEN=(110,150,90);INK=(10,10,14)
W=720
def sheetframe(path,frame,n,w=64,h=64):
    im=Image.open(path).convert('RGBA'); return im.crop((frame*w,0,frame*w+w,h))
def scale(im,k): return im.resize((im.width*k,im.height*k),Image.NEAREST)
def shadowtext(d,xy,t,f,fill=PAPER,anchor='la'):
    d.text((xy[0]+2,xy[1]+2),t,font=f,fill=(0,0,0),anchor=anchor); d.text(xy,t,font=f,fill=fill,anchor=anchor)
def chip(d,x,y,t,col=GOLD,h=38,f=24,fill=INK):
    w=int(d.textlength(t,font=fp(f)))+24
    d.rectangle((x,y,x+w,y+h),fill=fill,outline=col,width=3); d.text((x+w//2,y+h//2),t,font=fp(f),fill=col,anchor='mm'); return w
def tab(d,x,y,t,w=None,red=True):
    f=fd(28); w=w or int(d.textlength(t,font=f))+44; h=54
    d.polygon([(x+6,y),(x+w,y+4),(x+w-6,y+h),(x,y+h-4)],fill=RED if red else (250,246,238),outline=INK if not red else None)
    d.text((x+w//2,y+h//2),t,font=f,fill=PAPER if red else INK,anchor='mm'); return w
def build(kind,H,depth=3,fr=True):
    top=cap_title()
    im=Image.new('RGB',(W,H),(10,12,10)); 
    # background: the Descent's plate of this depth (hall for 1-4), darkened
    plate=Image.open(A+'visuals/descent/descent_hall.png').convert('RGB').resize((720,1280),Image.NEAREST)
    y0=max(0,1280-H); bg=plate.crop((0,y0,720,y0+H))
    bg=Image.blend(bg,Image.new('RGB',bg.size,(8,10,8)),.35); im.paste(bg,(0,0))
    im.paste(top,(0,0)); d=ImageDraw.Draw(im,'RGBA')
    # header: depth line + health band (numbers), over a soft dark ground
    d.rectangle((0,112,W,260),fill=(6,8,6,170))
    d.text((24,134),'PROFONDEUR %d SUR 24'%depth,font=fs(22),fill=(150,160,150),anchor='lm')
    d.text((24,176),'Votre santé',font=fp(22),fill=(150,160,150),anchor='lm')
    d.rectangle((190,164,W-130,188),fill=(70,10,14),outline=PAPER,width=2); d.rectangle((192,166,W-132,186),fill=RED)
    d.text((W-24,176),'29 / 29',font=fp(24),fill=PAPER,anchor='rm')
    if kind=='fight': title='Un sentier vivant'
    elif kind=='shop': title=None
    floor=H-150
    # fire
    fire=scale(sheetframe(A+'visuals/tower_bonfire/bonfire_loop.png',2,8),5)
    fx=360-fire.width//2+20; im.paste(fire,(fx,floor-fire.height+40),fire)
    # glow
    glow=Image.new('RGBA',(W,H),(0,0,0,0)); gd=ImageDraw.Draw(glow); gd.ellipse((fx-120,floor-120,fx+fire.width+120,floor+80),fill=(255,150,50,70)); im.paste(glow,(0,0),glow)
    d=ImageDraw.Draw(im,'RGBA')
    # hero seated left of the fire, Vica beside him
    hero=scale(sheetframe(A+'visuals/tower_bonfire/human_warrior_sit_east.png',8,9),4)
    hx=150; im.paste(hero,(hx,floor-hero.height+36),hero)
    dog=Image.open(A+'visuals/companion/dog_companion_animations/Sitting_down/rotations/east.png').convert('RGBA'); dog=scale(dog.crop(dog.getbbox()),3)
    im.paste(dog,(hx-150,floor-dog.height+34),dog)
    return im,d,floor,fx,fire
def cap_title():
    cap=Image.open('/tmp/desc/shop-740.png').convert('RGB'); return cap.crop((0,0,W,112))
