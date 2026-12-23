from v import *
def xs(x0,y0,x1,y1,y): return x0+(x1-x0)*(y-y0)/(y1-y0)
def common_bottom(pg,st,top,full):
    # dice 96 px (48 pt), kept strip, skills + class bar, buttons
    pg.panel([(0,top),(720,top),(720,top+176),(0,top+176)],dice_panel(st,96))
    pg.panel([(0,top+176),(720,top+176),(720,1384),(0,1384)],kept_arts_panel(full))
    pg.panel([(0,1384),(720,1384),(720,1480),(0,1480)],btns(st))
def V1(pg,st,foes,ally,full):
    # one tall scene, bars panel at the top
    nrows=foes+1+(1 if ally else 0); bh=nrows*RH+24
    pg.panel([(0,112),(720,112),(720,112+bh),(0,112+bh)],bars_panel(foes,ally,st))
    top=1384-176-170
    pg.panel([(0,112+bh),(720,112+bh),(720,top),(0,top)],scene(foes,ally,st))
    common_bottom(pg,st,top,full)
    return {'die':(90,top+80),'foe':(360,112+bh+260)}
def V2(pg,st,foes,ally,full):
    # one tall scene, bars panel low between the scene and the dice (slanted edges)
    nrows=foes+1+(1 if ally else 0); bh=nrows*RH+64
    top=1384-176-170; by=top-bh
    pg.panel([(0,112),(720,112),(720,by-30),(0,by+30)],scene(foes,ally,st))
    pg.panel([(0,by+30),(720,by-30),(720,top),(0,top)],bars_panel(foes,ally,st))
    common_bottom(pg,st,top,full)
    return {'die':(90,top+80),'foe':(360,112+300)}
def V3(pg,st,foes,ally,full):
    # two frames: the foes' scene above (their bars in its black band), the party from behind below (its bars in its band)
    nf=foes; top=1384-176-170
    cut=640 if foes>1 else 600
    fb=nf*RH+16+34; hb=(1+(1 if ally else 0))*RH+16+40
    def foescene(layer,d,bb,poly):
        scene(foes,False,st,hdr=True)(layer,d,bb,poly)
    pg.panel([(0,112),(720,112),(720,cut-24),(0,cut+24)],foescene_with_bars(foes,st,fb))
    pg.panel([(0,cut+24),(720,cut-24),(720,top),(0,top)],party_with_bars(ally,st,hb))
    common_bottom(pg,st,top,full)
    return {'die':(90,top+80),'foe':(360,112+250)}
def foescene_with_bars(foes,st,fb):
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.25),(x0,y0)); d=ImageDraw.Draw(layer)
        d.rectangle((x0,y0,x1,y0+74),fill=(8,8,12)); layer.paste(HDR,(x0,y0+4))
        top=y0+84; usable=h-84-fb
        fh=int(usable*{1:.95,2:.8,3:.7}[foes])
        xs_={1:[x0+w//2],2:[x0+w*0.3,x0+w*0.7],3:[x0+w*0.22,x0+w*0.5,x0+w*0.78]}[foes]
        ys_={1:[top],2:[top,top+20],3:[top+30,top,top+30]}[foes]
        for i,(cx,cy) in enumerate(zip(xs_,ys_)):
            s=south(BOSS[i],fh); layer.paste(s,(int(cx-s.width/2),int(cy)),s)
        d=ImageDraw.Draw(layer)
        R=[r for r in rows(foes,False,st) if r[0]=='foe']
        bars_panel_rows(layer,d,(x0,y1-fb-34,x1,y1-34),R,st,poly)
    return draw
def bars_panel_rows(layer,d,bb,R,st,poly):
    x0,y0,x1,y1=bb; d.rectangle(bb,fill=(6,6,10)); y=y0+8
    band=poly_mask(poly,8).getbbox(); bx0,bx1=band[0]+10,band[2]-26
    for kind,name,hp,num,intent,sh,aimedrow in R:
        cy=y+RH//2
        if kind=='ally': die_tile(d,bx0,cy-20,40)
        nx=bx0+(52 if kind=='ally' else 0)
        f=fd(28)
        wname=290 if len(R)<=2 else 196
        while d.textlength(name,font=f)>wname-(52 if kind=='ally' else 0): f=fd(f.size-1)
        d.text((nx,cy),name,font=f,fill=PAPER,anchor='lm')
        bx=bx0+wname+14; bw=(bx1-bx0)-wname-14-(140 if intent else 76)-34
        prev=.16 if (st=='held' and aimedrow) else None
        bar(d,bx,cy-19,bw,38,hp,num+('  −8' if prev else ''),prev=prev,fsz=26)
        xx=bx+bw+10
        if sh is not None: shield(d,xx,cy-15,sh,s=30); xx+=64
        if intent: chip(d,xx,cy-19,intent,h=38,f=22)
        y+=RH
def party_with_bars(ally,st,hb):
    def draw(layer,d,bb,poly):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.25,dy=200),(x0,y0)); d=ImageDraw.Draw(layer)
        R=[r for r in rows(1,ally,st) if r[0]!='foe']
        bars_panel_rows(layer,d,(x0,y0+40,x1,y0+40+hb),R,st,poly)
        bh=h-hb-24
        hbst=north('warrior',bh); layer.paste(hbst,(x0+(w//2-hbst.width//2 if not ally else w//2-hbst.width-10),y1-hbst.height+8),hbst)
        if ally:
            ab=north('rogue',int(bh*.9)); layer.paste(ab,(x0+w//2+10,y1-ab.height+8),ab)
    return draw
def V4(pg,st,foes,ally,full):
    # two frames: the scene (foes + party from behind, bars in its black band at the foot) and the dice/kept frame
    nrows=foes+1+(1 if ally else 0); bh=nrows*RH+16
    top=1384-176-170
    def sc(layer,d,bb,poly):
        x0,y0,x1,y1=bb; w,h=x1-x0,y1-y0
        layer.paste(bgcrop(w,h,.25),(x0,y0)); d=ImageDraw.Draw(layer)
        d.rectangle((x0,y0,x1,y0+74),fill=(8,8,12)); layer.paste(HDR,(x0,y0+4))
        usable=h-84-bh
        topf=y0+84
        fh=int(usable*{1:.6,2:.5,3:.42}[foes])
        xs_={1:[x0+w//2],2:[x0+w*0.3,x0+w*0.7],3:[x0+w*0.22,x0+w*0.5,x0+w*0.78]}[foes]
        ys_={1:[topf],2:[topf,topf+20],3:[topf+40,topf,topf+40]}[foes]
        for i,(cx,cy) in enumerate(zip(xs_,ys_)):
            s=south(BOSS[i],fh); layer.paste(s,(int(cx-s.width/2),int(cy)),s)
        bust=int(usable*.34); hb=north('warrior',bust)
        layer.paste(hb,(x0+(w//2-hb.width//2 if not ally else w//2-hb.width-10),y1-bh-hb.height+8),hb)
        if ally:
            ab=north('rogue',int(bust*.9)); layer.paste(ab,(x0+w//2+10,y1-bh-ab.height+8),ab)
        d=ImageDraw.Draw(layer)
        bars_panel_rows(layer,d,(x0,y1-bh-34,x1,y1-34),rows(foes,ally,st),st,poly)
    pg.panel([(0,112),(720,112),(720,top-26),(0,top+26)],sc)
    # frame 2: dice + kept + skills together, slanted top edge shared with the scene
    def lower(layer,d,bb,poly):
        x0,y0,x1,y1=bb; h=y1-y0
        layer.paste(bgcrop(x1-x0,h,.4,src=DICEBG),(x0,y0)); d=ImageDraw.Draw(layer)
        band=poly_mask(poly,10).getbbox(); bx0,bx1=band[0],band[2]
        cx=bx0+90; cy=y0+92
        die_cube(d,cx,cy,96,held=st=='held',ghost=st=='before')
        if st=='held': txt(d,(cx+66,cy),'Frappe 8',fd(32),anchor='lm')
        else: txt(d,(cx+66,cy),'Dé d’acier',fd(30),fill=GREY,anchor='lm')
        f=fs(26); t=HINT[st]
        while d.textlength(t,font=f)>bx1-bx0-24: f=fs(f.size-1)
        txt(d,((bx0+bx1)//2,y0+176),t,f,anchor='mm')
        fx=bx1-196; d.rounded_rectangle((fx,y0+50,fx+176,y0+94),radius=22,outline=GOLD,width=3,fill=(8,8,12)); d.text((fx+88,y0+72),'RAPIDE NON',font=fp(22),fill=GOLD,anchor='mm')
        # kept strip and class bar inside the same frame, separated by hairlines
        ky=y0+200
        d.line((x0+20,ky,x1-20,ky),fill=(80,90,100),width=2)
        txt(d,(bx0+14,ky+34),'Gardés',fd(28),shadow=False,anchor='lm')
        if full:
            die_cube(d,bx0+190,ky+40,60,face='6'); txt(d,(bx0+236,ky+40),'Frappe 6',fd(28),shadow=False,anchor='lm')
        else: txt(d,(bx0+130,ky+36),'Aucun dé gardé',fsi(28),fill=GREY,shadow=False,anchor='lm')
        ay=ky+74; d.line((x0+20,ay,x1-20,ay),fill=(80,90,100),width=2)
        cy2=ay+44
        txt(d,(bx0+10,cy2),'FUREUR',fp(24),fill=(200,110,60),shadow=False,anchor='lm')
        for i in range(5):
            c=bx0+130+i*26; d.polygon([(c,cy2-10),(c+10,cy2),(c,cy2+10),(c-10,cy2)],fill=(220,120,40) if i<3 else None,outline=(220,120,40))
        x=bx0+270
        for t in ('Arc-boutement ••','Coup d’épaule ••'):
            w=int(d.textlength(t,font=fp(22)))+22
            if x+w>bx1: break
            d.rounded_rectangle((x,cy2-22,x+w,cy2+22),radius=22,outline=(120,100,200),width=3); d.text((x+w//2,cy2),t,font=fp(22),fill=(150,130,220),anchor='mm'); x+=w+10
    pg.panel([(0,top+26),(720,top-26),(720,1384),(0,1384)],lower)
    pg.panel([(0,1384),(720,1384),(720,1480),(0,1480)],btns(st))
    return {'die':(90,top+130),'foe':(360,112+330)}
LAY={'V1':V1,'V2':V2,'V3':V3,'V4':V4}
CASES=[('1 ennemi, avant le lancer',1,False,'before',False),('1 ennemi, dé visé (−8)',1,False,'held',False),('3 ennemis + héros + allié, dé visé',3,True,'held',True)]
def build(name,case):
    _,foes,ally,st,full=case
    pg=Page(); info=LAY[name](pg,st,foes,ally,full)
    if st=='held' and info:
        aim(pg,(info['die'][0],my(info['die'][1])),(info['foe'][0],my(info['foe'][1])))
    return pg.im
if __name__=='__main__':
    for n in LAY:
        for i,c in enumerate(CASES): build(n,c).save(f'/tmp/page/{n}_{i}.png')
