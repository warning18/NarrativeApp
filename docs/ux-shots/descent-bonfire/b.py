from d import *
def flag(im,d,floor,x,label,foe=None,pale=False):
    # pole
    d.rectangle((x,floor-330,x+8,floor+36),fill=(60,50,40))
    cw=190 if foe else 120
    cloth=[(x+8,floor-320),(x+8-cw,floor-300),(x+8-cw+20,floor-230),(x+8,floor-210)]
    d.polygon(cloth,fill=(120,24,30) if not pale else (200,190,160))
    if foe:
        b=Image.open(A+'visuals/tower_banners/banner_beast.png').convert('RGBA').crop((0,0,96,96)); b=scale(b,2)
        im.paste(b,(x-170,floor-310),b)
        d.text((x-40,floor-235),'×1',font=fp(26),fill=PAPER,anchor='mm',stroke_width=2,stroke_fill=(0,0,0))
    else:
        d.line((x-90,floor-262,x-30,floor-262),fill=INK,width=8); d.polygon([(x-20,floor-262),(x-48,floor-282),(x-48,floor-242)],fill=INK)
    # caption
    d.rounded_rectangle((x-210,floor+54,x+30,floor+100),radius=6,fill=(8,10,8,210),outline=GOLD,width=2)
    d.text((x-90,floor+77),label,font=fd(26),fill=PAPER,anchor='mm')
def scene(kind,H):
    im,d,floor,fx,fire=build(kind,H,depth=5 if kind=='rest' else 3)
    ph=cap=None
    if kind=='fight':
        shadowtext(d,(24,230),'Elle ne veut que s’accrocher. Vous aussi.',fsi(26),fill=(210,220,205))
        w=chip(d,24,292,'Liane épineuse',GOLD,h=44,f=28); chip(d,24+w+14,292,'Embuscade',(220,80,70),h=44,f=26)
        flag(im,d,floor,640,'Entrer au combat',foe=True)
    elif kind=='shop':
        shadowtext(d,(24,230),'Quelqu’un a disposé ses marchandises sur',fsi(26),fill=(210,220,205)); shadowtext(d,(24,262),'un tronc tombé, et attend.',fsi(26),fill=(210,220,205))
        stall=scale(Image.open(A+'visuals/tower_bonfire/merchant_stall.png').convert('RGBA'),2)
        im.paste(stall,(430,floor-stall.height+30),stall)
        m=scale(sheetframe(A+'visuals/tower_bonfire/merchant_bearded_sit_east.png',8,9),4)
        m=m.transpose(Image.FLIP_LEFT_RIGHT); im.paste(m,(500,floor-m.height+36),m)
        d=ImageDraw.Draw(im,'RGBA')
        tab(d,400,floor-300,'Approcher')
        flag(im,d,floor,664,'Poursuivre',foe=None,pale=True)
    else:
        shadowtext(d,(24,230),'Des racines forment une voûte sur un coin de',fsi(26),fill=(210,220,205)); shadowtext(d,(24,262),'terre sèche. Rien ici ne chasse.',fsi(26),fill=(210,220,205))
        tab(d,300,floor-330,'Vous reposer'); tab(d,300,floor-262,'Vous entraîner',red=False)
        flag(im,d,floor,664,'Poursuivre',foe=None,pale=True)
    return im
if __name__=='__main__':
    from PIL import Image, ImageDraw, ImageFont
    f=ImageFont.truetype(A+'fonts/PixelifySans-Regular.ttf',16)
    for H,tag in ((1480,'740'),(1280,'640')):
        names=['fight','shop','rest']
        labs=['Un stop normal (combat)','Un stop de marchand','Un stop de repos']
        s=Image.new('RGB',(3*(360+14),2*(H//2+4)+30+40),(0,0,0)); d=ImageDraw.Draw(s)
        for i,k in enumerate(names):
            today=Image.open(f'/tmp/desc/{k}-{tag}.png').convert('RGB').resize((360,H//2),Image.LANCZOS)
            after=scene(k,H).resize((360,H//2),Image.LANCZOS)
            s.paste(today,(i*374,30)); s.paste(after,(i*374,30+H//2+4))
            d.text((i*374+4,6),labs[i]+' - aujourd\'hui',font=f,fill=(240,232,214)); d.text((i*374+4,30+H//2+4+H//2+6),labs[i]+' - apres',font=f,fill=(201,162,75))
        s.save(f'/tmp/dscene/board{tag}.png'); print(s.size)
