import os, math
from p import *
from l import aim
cap=Image.open('/tmp/party/d-start.png').convert('RGB')
HDR=cap.crop((0,128,720,194))              # the real header buttons (rules, terrain, weather, objective 0/3, retreat flag)
BOSS=['dock_overseer','rat_matriarch','smuggler_captain']
def south(n,h):
    im=Image.open(A+'visuals/boss_south/'+n+'.png').convert('RGBA'); im=im.crop(im.getbbox()); k=h/im.height
    return im.resize((max(1,int(im.width*k)),h),Image.NEAREST)
def north(n,h,crop=.58):
    im=Image.open(A+'visuals/hero_north/'+n+'.png').convert('RGBA'); im=im.crop(im.getbbox())
    im=im.crop((0,0,im.width,int(im.height*crop)))   # head and shoulders only
    k=h/im.height; return im.resize((max(1,int(im.width*k)),h),Image.NEAREST)
HINT={'before':'Lancez les dés du groupe, puis gardez ou relancez.','held':'Glissez le dé sur un ennemi : il frappera pour 8.'}
RH=78   # fixed line height of the bars panel (px at 2x)
def rows(foes,ally,state,aimed=0):
    r=[]
    for i in range(foes):
        r.append(('foe',['Voyou','Bandit des rues','Auxiliaire'][i] if foes>1 else 'Voyou des bas-quartiers',[.76,.9,.55][i],['42 / 55','50 / 55','27 / 49'][i],'ATQ 6',[2,0,1][i], i==aimed))
    r.append(('hero','Vous',1.0,'29 / 29',None,0,False))
    if ally: r.append(('ally','Gardien',.8,'22 / 28',None,0,False))
    return r
def bars_panel(foes,ally,state,title=False):
    R=rows(foes,ally,state)
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; d.rectangle(bb,fill=(6,6,10))
        band=poly_mask(poly,8).getbbox(); bx0,bx1=band[0]+10,band[2]-26
        y=y0+((y1-y0)-len(R)*RH)//2
        for kind,name,hp,num,intent,sh,aimedrow in R:
            cy=y+RH//2
            if kind=='ally': die_tile(d,bx0,cy-20,40)
            nx=bx0+(52 if kind=='ally' else 0)
            f=fd(28)
            wname=290 if len(R)<=2 else 196
            while d.textlength(name,font=f)>wname-(52 if kind=='ally' else 0): f=fd(f.size-1)
            d.text((nx,cy),name,font=f,fill=PAPER,anchor='lm')
            bx=bx0+wname+14; bw=(bx1-bx0)-wname-14-(140 if intent else 76)-34
            prev=.16 if (state=='held' and aimedrow) else None
            bar(d,bx,cy-19,bw,38,hp,num+('  −8' if prev else ''),prev=prev,fsz=26)
            xx=bx+bw+10
            if sh is not None:
                shield(d,xx,cy-15,sh,s=30); xx+=64
            if intent: chip(d,xx,cy-19,intent,h=38,f=22)
            y+=RH
    return draw
def die_tile(d,x,y,s=40):
    d.rectangle((x,y,x+s,y+s),fill=(40,40,52),outline=GREY,width=2)
    d.polygon([(x+s//2,y+6),(x+s-7,y+s-7),(x+7,y+s-7)],fill=(120,30,30),outline=PAPER)
def scene(foes,ally,state,hdr=True,bars_in=None):
    """one tall scene: foes at the top facing us, the party from behind at the bottom"""
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.25),(x0,y0)); d=ImageDraw.Draw(layer)
        top=y0+(78 if hdr else 20)
        if hdr:
            d.rectangle((x0,y0,x1,y0+74),fill=(8,8,12)); layer.paste(HDR,(x0,y0+4))
        usable=(y1-top)
        fh={1:int(usable*.52),2:int(usable*.40),3:int(usable*.34)}[foes]
        xs={1:[x0+w//2],2:[x0+w*0.30,x0+w*0.70],3:[x0+w*0.22,x0+w*0.5,x0+w*0.78]}[foes]
        ys={1:[top+20],2:[top+20,top+40],3:[top+60,top+10,top+60]}[foes]
        for i,(cx,cy) in enumerate(zip(xs,ys)):
            s=south(BOSS[i],fh); layer.paste(s,(int(cx-s.width/2),int(cy)),s)
        d=ImageDraw.Draw(layer)
        # the party from behind: head and shoulders, bottom of the frame, cut by it
        bh=int(usable*.34)
        hb=north('warrior',bh); layer.paste(hb,(x0+(w//2-hb.width//2 if not ally else w//2-hb.width-10),y1-hb.height+8),hb)
        if ally:
            ab=north('rogue',int(bh*.9)); layer.paste(ab,(x0+w//2+10,y1-ab.height+8),ab)
        d=ImageDraw.Draw(layer)
        if bars_in: bars_in(layer,d,(x0,y1-bars_in.h,x1,y1),poly)
    return draw
def dice_panel(state,s=96,kept_full=False,fast=True):
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.35,src=DICEBG),(x0,y0)); d=ImageDraw.Draw(layer)
        band=poly_mask(poly,10).getbbox(); bx0,bx1=band[0],band[2]
        cx=bx0+90; cy=y0+h//2-18
        die_cube(d,cx,cy,s,held=state=='held',ghost=state=='before')
        if state=='held': txt(d,(cx+s//2+18,cy),'Frappe 8',fd(32),anchor='lm')
        else: txt(d,(cx+s//2+18,cy),'Dé d’acier',fd(30),fill=GREY,anchor='lm')
        f=fs(26); t=HINT[state]
        while d.textlength(t,font=f)>bx1-bx0-24: f=fs(f.size-1)
        txt(d,((bx0+bx1)//2,y1-24),t,f,anchor='mm')
        if fast:
            fx=bx1-196; d.rounded_rectangle((fx,y0+14,fx+176,y0+58),radius=22,outline=GOLD,width=3,fill=(8,8,12)); d.text((fx+88,y0+36),'RAPIDE NON',font=fp(22),fill=GOLD,anchor='mm')
    return draw
def kept_panel(full=False):
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2; d.rectangle(bb,fill=(24,36,44))
        band=poly_mask(poly,8).getbbox(); bx0=band[0]+14
        txt(d,(bx0,cy-14),'Gardés',fd(28),shadow=False,anchor='lm'); txt(d,(bx0,cy+16),'1/1' if full else '0/1',fp(22),fill=GREY,shadow=False,anchor='lm')
        if full:
            die_cube(d,bx0+190,cy,64,face='6'); txt(d,(bx0+240,cy),'Frappe 6',fd(28),shadow=False,anchor='lm')
            txt(d,(bx0+410,cy),'touchez deux fois : reposer',fsi(24),fill=GREY,shadow=False,anchor='lm')
        else: txt(d,(bx0+120,cy),'Aucun dé gardé',fsi(28),fill=GREY,shadow=False,anchor='lm')
    return draw
def kept_arts_panel(full):
    kd=kept_panel(full); ad=arts_panel()
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; mid=(y0+y1)//2
        kd(layer,d,(x0,y0,x1,mid),poly); ad(layer,d,(x0,mid,x1,y1),poly)
        d.line((x0+10,mid,x1-10,mid),fill=(80,90,100),width=2)
    return draw
def arts_panel():
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2; d.rectangle(bb,fill=(20,16,14))
        band=poly_mask(poly,8).getbbox(); bx0,bx1=band[0]+10,band[2]-10
        txt(d,(bx0,cy),'FUREUR',fp(24),fill=(200,110,60),shadow=False,anchor='lm')
        for i in range(5):
            cx=bx0+130+i*26; d.polygon([(cx,cy-10),(cx+10,cy),(cx,cy+10),(cx-10,cy)],fill=(220,120,40) if i<3 else None,outline=(220,120,40))
        x=bx0+270
        for t in ('Arc-boutement ◆◆','Coup d’épaule ◆◆'):
            t=t.replace('◆◆','••'); w=int(d.textlength(t,font=fp(22)))+22
            if x+w>bx1: break
            d.rounded_rectangle((x,cy-22,x+w,cy+22),radius=22,outline=(120,100,200),width=3); d.text((x+w//2,cy),t,font=fp(22),fill=(150,130,220),anchor='mm'); x+=w+10
    return draw
def btns(state):
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; cy=(y0+y1)//2; d.rectangle(bb,fill=(14,14,20))
        d.rectangle((x0+16,y0+12,x0+88,y1-12),outline=PAPER,width=3); d.rectangle((x0+34,cy-14,x0+70,cy+16),outline=PAPER,width=3)
        if state=='before':
            d.rectangle((x0+104,y0+12,x1-16,y1-12),fill=RED); d.text(((x0+104+x1-16)//2,cy),'Lancer le dé',font=fp(34),fill=PAPER,anchor='mm')
        else:
            mid=(x0+104+x1-16)//2
            d.rectangle((x0+104,y0+12,mid-6,y1-12),outline=PAPER,width=3); d.text(((x0+104+mid-6)//2,cy),'Relancer (2)',font=fp(28),fill=PAPER,anchor='mm')
            d.rectangle((mid+6,y0+12,x1-16,y1-12),fill=RED); d.text(((mid+6+x1-16)//2,cy),'Confirmer',font=fp(32),fill=PAPER,anchor='mm')
    return draw
