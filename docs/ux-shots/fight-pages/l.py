from p import *
HINT={'before':'Lancez les dés du groupe, puis gardez ou relancez.','held':'Glissez le dé sur l’ennemi : il frappera pour 8.'}
def fighter(who,fh,state,plate_pos='top',plate_w=None,namesz=34,barh=36,sprite_dx=0,intent=True,floor=None,side='left'):
    def draw(layer,d,bb,poly=None):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.25),(x0,y0)); d=ImageDraw.Draw(layer)
        fh2=int(fh*YS)
        if who=='foe': s=spr('axe_soldier',fh2)
        else: s=hero(fh2)
        sx=x0+(w-s.width)//2+sprite_dx; sy=(int(my(floor)) if floor else y1-18)-s.height
        layer.paste(s,(sx,sy),s); d=ImageDraw.Draw(layer)
        ph_=namesz+barh+24+46
        py=y0+10 if plate_pos=='top' else y1-10-ph_
        band=poly_mask(poly,10).crop((0,py,W,py+ph_)).getbbox()
        px0,px1=band[0],band[2]
        if plate_w:
            if side=='left': px1=min(px1,px0+plate_w)
            else: px0=max(px0,px1-plate_w)
        pw=px1-px0+12
        if who=='foe':
            prev=.16 if state=='held' else None
            num='42 / 55' if state!='held' else '42 / 55  −8'
            plate(d,px0,py,pw-12,'Voyou des bas-quartiers' if (px1-px0)>330 else 'Voyou',0.76,num,intent='ATQ 6' if intent else None,sh=2,prev=prev,namesz=namesz,barh=barh)
        else:
            plate(d,px0,py,pw-12,'Vous',1.0,'29 / 29',intent=None,sh=0,namesz=namesz,barh=barh)
    return draw
def dice(state,s=96,hint=True,hintsz=22):
    def draw(layer,d,bb,poly=None):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.35,src=DICEBG),(x0,y0)); d=ImageDraw.Draw(layer)
        cx=x0+w//2; cy=y0+h//2-(14 if hint else 0)-(18 if (state=='held' and w<340) else 0)
        die_cube(d,cx,cy,s,held=state=='held',ghost=state=='before')
        if state=='held':
            if w<340: txt(d,(cx,cy+s//2+22),'Frappe 8',fd(28),anchor='mm')
            else: txt(d,(cx+s//2+16,cy),'Frappe 8',fd(30),anchor='lm')
        if hint:
            t=HINT[state]; f=fs(hintsz)
            band=poly_mask(poly,14).crop((0,y1-44,W,y1-4)).getbbox()
            while d.textlength(t,font=f)>band[2]-band[0]-12: f=fs(f.size-1)
            txt(d,((band[0]+band[2])//2,y1-22),t,f,anchor='mm')
    return draw
def kept():
    def draw(layer,d,bb,poly=None):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2
        d.rectangle(bb,fill=(24,36,44))
        txt(d,(x0+24,cy-12),'Gardés',fd(26),shadow=False,anchor='lm'); txt(d,(x0+24,cy+16),'0/1',fp(20),fill=GREY,shadow=False,anchor='lm')
        txt(d,(x0+170,cy),'Aucun dé gardé',fsi(26),fill=GREY,shadow=False,anchor='lm')
    return draw
def cbar():
    def draw(layer,d,bb,poly=None):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2; d.rectangle(bb,fill=(20,16,14))
        txt(d,(x0+16,cy),'FUREUR',fp(24),fill=(200,110,60),shadow=False,anchor='lm')
        for i in range(5):
            cx=x0+(122 if x1-x0<330 else 190)+i*(26 if x1-x0<330 else 36); d.polygon([(cx,cy-12),(cx+12,cy),(cx,cy+12),(cx-12,cy)],fill=(220,120,40) if i<3 else None,outline=(220,120,40))
    return draw
def btns(state):
    def draw(layer,d,bb,poly=None):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2; d.rectangle(bb,fill=(14,14,20))
        d.rectangle((x0+16,y0+12,x0+88,y1-12),outline=PAPER,width=3); d.rectangle((x0+34,cy-14,x0+70,cy+16),outline=PAPER,width=3); d.line((x0+30,cy-14,x0+74,cy-14),fill=PAPER,width=3)
        if state=='before':
            d.rectangle((x0+104,y0+12,x1-16,y1-12),fill=RED); d.text(((x0+104+x1-16)//2,cy),'Lancer le dé',font=fp(34),fill=PAPER,anchor='mm')
        else:
            mid=(x0+104+x1-16)//2
            d.rectangle((x0+104,y0+12,mid-6,y1-12),outline=PAPER,width=3); d.text(((x0+104+mid-6)//2,cy),'Relancer (2)',font=fp(28),fill=PAPER,anchor='mm')
            d.rectangle((mid+6,y0+12,x1-16,y1-12),fill=RED); d.text(((mid+6+x1-16)//2,cy),'Confirmer',font=fp(32),fill=PAPER,anchor='mm')
    return draw
def chips():
    def draw(layer,d,bb,poly=None):
        pass
    return draw
def aim(page,frm,to):
    d=ImageDraw.Draw(page.im)
    import math
    (x0,y0),(x1,y1)=frm,to; n=int(math.hypot(x1-x0,y1-y0)//22)
    for i in range(n):
        t0=i/n; t1=(i+.55)/n
        d.line((x0+(x1-x0)*t0,y0+(y1-y0)*t0,x0+(x1-x0)*t1,y0+(y1-y0)*t1),fill=GOLD,width=6)
    d.ellipse((x1-14,y1-14,x1+14,y1+14),outline=GOLD,width=5)
def build(layout,state):
    pg=Page(); info=layout(pg,state); 
    if state=='held' and info: aim(pg,(info['die'][0],my(info['die'][1])),(info['foe'][0],my(info['foe'][1])))
    return pg.im
