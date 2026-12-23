from PIL import Image, ImageDraw, ImageFont
A='/home/user/NarrativeApp/assets/'
fd=lambda s: ImageFont.truetype(A+'fonts/IMFellEnglishSC-Regular.ttf',s)
fp=lambda s: ImageFont.truetype(A+'fonts/PixelifySans-Regular.ttf',s)
PAPER=(240,232,214);GOLD=(201,162,75);RED=(176,28,36);DARK=(12,13,18)
def sprite(p,h,flip=False):
    im=Image.open(A+'visuals/'+p).convert('RGBA'); k=max(1,h//im.height)
    im=im.resize((im.width*k,im.height*k),Image.NEAREST)
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im
def die(d,x,y,s=34,lit=False):
    d.rectangle((x,y,x+s,y+s),fill=(40,40,52),outline=GOLD if lit else (140,140,150),width=2)
    d.polygon([(x+s//2,y+5),(x+s-6,y+s-6),(x+6,y+s-6)],fill=(120,30,30),outline=PAPER)
    d.text((x+s//2,y+s-12),'3',font=fp(14),fill=PAPER,anchor='mm')
def party2(src,box,lit=False,compact=False):
    """src: full screenshot; box: (y0,y1) of the party panel. returns edited copy"""
    im=src.copy(); d=ImageDraw.Draw(im)
    y0,y1=box; h=y1-y0
    hero=src.crop((45,y0,215,y1-10))              # the hero's figure cell, as drawn
    # clear the plate area
    d.rectangle((215,y0+12,690,y1-14),fill=DARK)
    d.rectangle((45,y0+12,214,y1-14),fill=DARK)
    im.paste(hero,(45,y0))
    def plate(x,name,hp,txt,shield=True,fighter=False):
        d.text((x,y0+30),name,font=fd(26),fill=PAPER,anchor='lm')
        d.rectangle((x,y0+52,x+170,y0+72),fill=(70,10,14)); d.rectangle((x,y0+52,x+int(170*hp),y0+72),fill=RED)
        d.text((x+85,y0+62),txt,font=fp(15),fill=PAPER,anchor='mm')
        if not compact:
            d.rectangle((x,y0+84,x+54,y0+112),outline=PAPER,width=2); d.text((x+27,y0+98),'⛨ 0',font=fp(15),fill=PAPER,anchor='mm')
            if fighter: die(d,x+66,y0+80,lit=lit)
    plate(222,'Vous',1.0,'29 / 29')
    # divider
    d.line((388,y0+12,368,y1-14),fill=PAPER,width=3)
    f=sprite('fighters/hooded_merc_idle_west.png',128,flip=True)
    im.paste(f,(380,y0+(h-f.height)//2-6),f)
    plate(470,'Gardien',0.8,'22 / 28',fighter=True)
    if compact: die(d,640,y0+20,s=30,lit=lit)
    if lit:
        d.line((372,y0+14,690,y0+14),fill=GOLD,width=4); d.line((372,y1-16,690,y1-16),fill=GOLD,width=4)
        d.line((690,y0+14,690,y1-16),fill=GOLD,width=4)
    return im
caps={}
a=Image.open('/tmp/party/d-start.png').convert('RGB')   # 1 foe 360x740
b=Image.open('/tmp/party/b-start.png').convert('RGB')   # 3 foes 360x740
c=Image.open('/tmp/party/c-start.png').convert('RGB')   # 3 foes 360x640
ea=party2(a,(486,702)); eb=party2(b,(596,806),lit=True); ec=party2(c,(484,692),compact=True)
ea.save('mid-a.png'); eb.save('mid-b.png'); ec.save('mid-c.png')
