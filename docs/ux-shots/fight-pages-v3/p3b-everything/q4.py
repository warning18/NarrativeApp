from q3 import *
import q2
def compact_header(cv,top_y):
    d=ImageDraw.Draw(cv.im); HHt=84
    d.rectangle((0,0,W,HHt),fill=BG_HDR)
    d.polygon([(52,42),(76,24),(76,34),(90,34),(90,50),(76,50),(76,60)],fill=(150,150,160))
    f=fd(22); t='Combat : Soldat de l’Inquisition'
    while d.textlength(t,font=f)>186: t=t[:-2]
    d.text((104,30),t+'…',font=f,fill=PAPER,anchor='lm'); d.text((104,58),'La Tour de Cendre · étage 13',font=fp(15),fill=GREY,anchor='lm')
    cv.im.paste(HDR.crop((20,0,335,66)),(300,9)); cv.im.paste(HDR.crop((610,0,705,66)),(622,9))
    return HHt
def build(cfg):
    cv=Canvas(); foes=cfg['foes']; nf=len(foes); party=cfg['party']
    BTN=96; compact=not S740
    Dh=410 if S740 else 360
    if compact:
        d0=ImageDraw.Draw(cv.im); d0.rectangle((0,0,W,112),fill=PAGE); top=compact_header(cv,0); y=0
        dtop=H-BTN-Dh
    else:
        if cfg.get('header')=='descent':
            d=ImageDraw.Draw(cv.im); d.rectangle((120,20,560,100),fill=BG_HDR)
            d.text((145,44),'Combat : Soldat de l’Inquisition',font=fd(24),fill=PAPER,anchor='lm'); d.text((145,76),'La Descente verte · profondeur 7 · Pluie',font=fp(21),fill=PAPER,anchor='lm')
        y=112; dtop=H-BTN-Dh; top=y+74
    strip=cfg.get('strip')
    def stripdraw(lay,d,bb,poly):
        d.rectangle(bb,fill=(8,8,12))
        if strip is None: lay.paste(HDR,(0,bb[1]+4)); return
        x=14
        for g,col,badge in strip:
            d.rectangle((x,bb[1]+8,x+58,bb[1]+66),fill=(20,22,30),outline=col,width=2); glyph(d,x+29,bb[1]+37,g,col)
            if badge is not None:
                t=str(badge); d.rectangle((x+36,bb[1]+50,x+62,bb[1]+70),fill=(0,0,0)); d.text((x+49,bb[1]+60),t,font=fp(15),fill=PAPER,anchor='mm')
            x+=68
    if not compact: cv.panel(rect(0,y,W,y+74),stripdraw,ring=False)
    lone=(nf==1)
    xsF={1:[480],2:[200,520],3:[125,360,595]}[nf]
    xsPl={1:[160],2:[200,520],3:[125,360,595]}[nf]
    plw=232 if nf>1 else 310
    sz=24; scn=dtop-top
    cut=top+int(scn*(.52 if S740 else .55)); s=26 if S740 else 22
    gy=cut-s-18; ph0=top+8
    fs_=[dict(f) for f in foes]
    PH=max(plate_h(f,plw) for f in fs_)
    if lone: fh=gy-(top+6)
    else: fh=min(gy-(ph0+PH+12),230)
    L=Image.new('RGBA',(W,H),(0,0,0,0))
    aim=[i for i,f in enumerate(foes) if f.get('aimed')]
    dcx=150; dcy=dtop+22+(176 if S740 else 120)//2
    if aim:
        tx=xsF[aim[0]]; ld=ImageDraw.Draw(L); yh=gy+16
        pts=[(dcx,dtop+14),(dcx,yh)]+([(tx,yh)] if abs(tx-dcx)>20 else [])+[(tx,gy+2)]
        for a,b in zip(pts,pts[1:]): dashed(ld,a,b)
    def foesc(lay,d,bb,poly):
        lay.paste(bgcrop(W,cut+s-top,.3),(0,top)); floor(lay,0,0,W,cut+s,cut-int((cut-top)*.30))
        imgs=[]
        for i,f in enumerate(foes):
            img=boss_img(f['sprite'],fh) if f.get('boss') else foe_img(f['sprite'],fh)
            fl=f.get('flags',())
            if 'down' in fl: img=dim_sprite(img,'down')
            if 'frozen' in fl: img=dim_sprite(img,'frozen')
            px=int(xsF[i]-img.width/2); py=int(gy+4-img.height); imgs.append(img)
            shadow(lay,xsF[i],int(gy),img.width*.8,14)
            if 'windup' in fl: glow(lay,img,px,py)
            lay.paste(img,(px,py),img)
        if cfg.get('aimline',True): lay.paste(L,(0,0),L)
        d=ImageDraw.Draw(lay)
        for i,f in enumerate(foes):
            sp=fs_[i]; fl=f.get('flags',())
            if 'stunned' in fl: sp['stunned']=True
            if 'down' in fl: sp['down']=True
            plate2(d,xsPl[i],ph0,plw,sp,sz,rows_h=PH-(58+40+40+8))
            if f.get('aimed'): ring_at(lay,xsF[i],int(gy),130 if not lone else 190,28)
            if 'stunned' in fl: stars(d,xsF[i],int(gy-imgs[i].height-8))
            if f.get('float'): floattxt(d,xsF[i],int(gy-imgs[i].height*.5),*f['float'])
    cv.panel([(0,top-1),(W,top-1),(W,cut-s),(0,cut+s)],foesc)
    ps=[dict(p) for p in party]; pw=224
    PHp=max(plate_h(p,pw) for p in ps)
    xsP={1:[540],2:[330,570]}[len(party)]
    def partysc(lay,d,bb,poly):
        lay.paste(bgcrop(W,dtop-(cut-s),.34,dy=180),(0,cut-s)); floor(lay,0,0,W,dtop,cut+int((dtop-cut)*.35))
        lay.paste(L,(0,0),L) if cfg.get('aimline',True) else None
        d=ImageDraw.Draw(lay)
        hzp=dtop+10; availh=hzp-(cut+s)-PHp-4
        k=min(4.4,max(2.2,availh/(44*.74)))
        for i,p in enumerate(party):
            im=(hero_img(46*k) if p['who']=='hero' else ally_img(46*k)); im=im.crop((0,0,im.width,int(im.height*(.74 if p['who']=='hero' else .70))))
            if p.get('down'): im=dim_sprite(im,'down')
            lay.paste(im,(int(xsP[i]-im.width/2),int(hzp-im.height)),im)
            sp=ps[i]
            if p.get('down'): sp['down']=True
            plate2(d,xsP[i],int(hzp-im.height-PHp),pw,sp,sz,rows_h=PHp-(58+40+40+8))
            if p.get('float'): floattxt(d,xsP[i],int(hzp-im.height*.5),*p['float'])
            if p.get('down'): d.text((xsP[i],int(hzp-im.height//2)),'Hors combat',font=fd(26),fill=PAPER,anchor='mm',stroke_width=2,stroke_fill=(0,0,0))
    cv.panel([(0,cut+s),(W,cut-s),(W,dtop+6),(0,dtop+6)],partysc)
    if cfg.get('gutter'):
        d=ImageDraw.Draw(cv.im); t=cfg['gutter']; f=fp(24); w=int(d.textlength(t,font=f))+70
        d.rectangle((360-w//2,cut-24,360+w//2,cut+24),fill=(8,8,12),outline=(255,150,60),width=3)
        d.polygon([(360-w//2+16,cut+12),(360-w//2+34,cut+12),(360-w//2+25,cut-12)],fill=(255,150,60)); d.text((360-w//2+44,cut),t,font=f,fill=PAPER,anchor='lm')
    sheetdraw(cv,cfg,dtop,Dh,L)
    bottom(cv,cfg)
    if cfg.get('popin'): popin(cv,cfg['popin'],top,dtop)
    return cv.im
