from q import *
from PIL import ImageFilter
BG_HDR=cap.getpixel((600,100))
def pill(d,x,y,t,col,f=20,h=40,cost=None,dim=False):
    w=int(d.textlength(t,font=fp(f)))+26+(30 if cost is not None else 0)
    c=tuple(int(v*.45) for v in col) if dim else col
    d.rounded_rectangle((x,y,x+w,y+h),radius=h//2,outline=c,width=3,fill=(10,10,16))
    d.text((x+14,y+h//2),t,font=fp(f),fill=c,anchor='lm')
    if cost is not None: d.text((x+w-20,y+h//2),str(cost),font=fp(f),fill=c,anchor='mm')
    return w
def pips(d,x,y,n,lit,col,s=22,gap=6,shape='d',row=None):
    for i in range(n):
        cx=x+i*(s+gap)+s//2
        pts=[(cx,y),(cx+s//2,y+s//2),(cx,y+s),(cx-s//2,y+s//2)] if shape=='d' else [(cx-s//2,y),(cx+s//2,y),(cx+s//2,y+s),(cx-s//2,y+s)]
        d.polygon(pts,fill=col if i<lit else None,outline=col)
def classbar(d,x0,y0,w,kind):
    """returns the block's height"""
    L=fp(22)
    if kind=='fury':
        d.text((x0,y0+22),'FUREUR',font=L,fill=(255,120,50),anchor='lm'); pips(d,x0+130,y0+10,5,3,(255,120,50),s=24)
        d.rectangle((x0+130-6,y0+4,x0+130+5*30+2,y0+40),outline=GOLD,width=2); d.text((x0+330,y0+22),'LOURD à 5 (dégâts ×2,5)',font=fp(20),fill=GOLD,anchor='lm')
        x=x0; y=y0+50
        for t,c,col,dim in [('Prix du sang',0,(220,120,60),False),('Arc-boutement',2,(110,150,200),False),("Coup d'épaule",2,(160,110,200),False),('Bélier',4,(220,110,60),True)]:
            ww=int(d.textlength(t,font=fp(20)))+26+30
            if x+ww>x0+w: x=x0; y+=46
            x+=pill(d,x,y,t,col,20,40,c,dim)+10
        return y+46-y0
    if kind=='edge':
        d.text((x0,y0+22),'FIL',font=L,fill=(170,190,205),anchor='lm'); pips(d,x0+80,y0+10,5,4,(170,190,205),s=22,shape='d')
        d.text((x0+330,y0+22),'FIL ×2 crit. à 5',font=fp(20),fill=GOLD,anchor='lm')
        x=x0; y=y0+50
        for t in ['Mains lestes','Retourner la lame','Coup bas']:
            ww=int(d.textlength(t,font=fp(20)))+26
            if x+ww>x0+w: x=x0; y+=46
            x+=pill(d,x,y,t,(170,190,205),20,40)+10
        return y+46-y0
    if kind=='aim':
        d.text((x0,y0+22),'VISÉE',font=L,fill=(110,200,120),anchor='lm'); pips(d,x0+110,y0+10,5,5,(110,200,120),s=22)
        d.rectangle((x0+104,y0+4,x0+110+5*28+4,y0+40),outline=GOLD,width=2); d.text((x0+330,y0+22),'TIR VISÉ ×1,5 · perce',font=fp(20),fill=GOLD,anchor='lm')
        x=x0; y=y0+50
        for t in ['Souffle posé','Entrave','Patience']:
            ww=int(d.textlength(t,font=fp(20)))+26
            if x+ww>x0+w: x=x0; y+=46
            x+=pill(d,x,y,t,(110,200,120),20,40)+10
        d.text((x0+w,y0+70),'relancer disperse la visée',font=fp(16),fill=GREY,anchor='rm')
        return y+46-y0
    if kind=='fire':
        # the largest state: a 60-HP hero has 30 pips, all lit: drawn as one segmented gauge
        d.text((x0,y0+22),'FEU',font=L,fill=(255,120,40),anchor='lm')
        gx=x0+80; gw=w-80-170; seg=30
        d.rectangle((gx-4,y0+8,gx+gw+4,y0+38),outline=GOLD,width=2,fill=(40,14,8))
        sw=gw/seg
        for i in range(seg): d.rectangle((gx+i*sw+1,y0+11,gx+(i+1)*sw-2,y0+35),fill=(235,110,30))
        d.text((x0+w,y0+22),'30/30 PLEIN',font=fp(20),fill=GOLD,anchor='rm')
        d.text((x0,y0+60),'encaisse les coups d’abord, puis brûle l’ennemi',font=fs(22),fill=GREY,anchor='lm')
        x=x0; y=y0+80
        for t in ['Garde de braise','Garder la braise','Sanctuaire']:
            ww=int(d.textlength(t,font=fp(20)))+26
            if x+ww>x0+w: x=x0; y+=46
            x+=pill(d,x,y,t,(255,150,60),20,40)+10
        return y+46-y0
    if kind=='drawer':
        d.text((x0,y0+22),'ENCRE',font=L,fill=(120,150,255),anchor='lm'); pips(d,x0+100,y0+10,10,7,(120,150,255),s=20,gap=5,shape='s'); d.text((x0+100+10*25+14,y0+22),'7/10',font=fp(20),fill=PAPER,anchor='lm')
        pill(d,x0+w-150,y0,'Traits',(120,150,255),22,44)
        x=x0; y=y0+52
        d.text((x0,y),'PASSIFS',font=fp(16),fill=GREY,anchor='lt'); y+=22
        for t in ['Page cassante','Plume de givre','Règle brisée','Le dernier trait']:
            ww=int(d.textlength(t,font=fp(20)))+26
            if x+ww>x0+w: x=x0; y+=46
            x+=pill(d,x,y,t,(60,150,190),20,40)+10
        return y+46-y0
    return 0
def dim_sprite(img,mode):
    a=img.split()[3]
    if mode=='down':
        g=ImageOps_gray(img); g.putalpha(a.point(lambda v:int(v*.4))); return g
    if mode=='frozen':
        t=Image.new('RGBA',img.size,(120,190,240,255)); b=Image.blend(img.convert('RGBA'),t,.45); b.putalpha(a); return b
    return img
def ImageOps_gray(img):
    g=img.convert('L').convert('RGBA'); return g
def glow(lay,img,x,y,col=(235,70,40),r=4):
    a=img.split()[3].filter(ImageFilter.MaxFilter(2*r+1))
    g=Image.new('RGBA',img.size,col+(255,)); g.putalpha(a.point(lambda v:200 if v else 0)); lay.paste(g,(x,y),g)
def build(cfg):
    cv=Canvas(); foes=cfg['foes']; nf=len(foes); party=cfg['party']
    # header
    if cfg.get('header')=='descent':
        d=ImageDraw.Draw(cv.im); d.rectangle((120,20,560,100),fill=BG_HDR)
        d.text((145,44),'Combat : Soldat de l’Inquisition',font=fd(24),fill=PAPER,anchor='lm'); d.text((145,76),'La Descente verte · profondeur 7 · Pluie',font=fp(21),fill=PAPER,anchor='lm')
    y=112; BTN=96
    Dh=410 if S740 else 360; dtop=H-BTN-Dh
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
    cv.panel(rect(0,y,W,y+74),stripdraw,ring=False); top=y+74
    xsF={1:[360],2:[200,520],3:[125,360,595]}[nf]
    plw=232 if nf>1 else 420
    sz=24
    scn=dtop-top
    cut=top+int(scn*(.52 if S740 else .56)); s=26 if S740 else 22
    gy=cut-s-18; ph0=top+8
    feetmode=cfg.get('chips_at')=='feet'
    fs_=[dict(f) for f in foes]
    if feetmode:
        for f in fs_: f['_chips']=f.pop('chips',[]); f['_marks']=f.pop('marks',[])
    PH=max(plate_h(f,plw) for f in fs_)
    rowsH=PH-(58+40+40+8)
    fh=gy-(ph0+PH+12+(44 if feetmode else 0))
    fh=min(fh,230) if nf>1 else min(fh,330)
    L=Image.new('RGBA',(W,H),(0,0,0,0))
    aim=[i for i,f in enumerate(foes) if f.get('aimed')]
    dcx=150; dcy=dtop+22+(176 if S740 else 120)//2
    if aim:
        # the line climbs the left margin (clear of every plate), runs along the ground under the feet, then up to the ring
        tx=xsF[aim[0]]; ld=ImageDraw.Draw(L); yh=gy+16
        pts=[(dcx,dtop+14),(dcx,yh)]+([(tx,yh)] if abs(tx-dcx)>20 else [])+[(tx,gy+2)]
        for a,b in zip(pts,pts[1:]): dashed(ld,a,b)
    cfg['_fh']=fh
    def foesc(lay,d,bb,poly):
        lay.paste(bgcrop(W,cut+s-y,.3),(0,y)); floor(lay,0,0,W,cut+s,cut-int((cut-top)*.30))
        d=ImageDraw.Draw(lay); d.rectangle((0,y,W,y+74),fill=(8,8,12)); stripdraw(lay,d,(0,y,W,y+74),None)
        for i,f in enumerate(foes):
            if f.get('boss'): img=boss_img(f['sprite'],int(fh*1.0))
            else: img=foe_img(f['sprite'],fh)
            fl=f.get('flags',())
            if 'down' in fl: img=dim_sprite(img,'down')
            if 'frozen' in fl: img=dim_sprite(img,'frozen')
            px=int(xsF[i]-img.width/2); py=int(gy+4-img.height)
            shadow(lay,xsF[i],int(gy),img.width*.8,14)
            if 'windup' in fl: glow(lay,img,px,py)
            lay.paste(img,(px,py),img)
        if cfg.get('aimline',True): lay.paste(L,(0,0),L)
        d=ImageDraw.Draw(lay)
        for i,f in enumerate(foes):
            sp=fs_[i]; fl=f.get('flags',())
            if 'stunned' in fl: sp['stunned']=True
            if 'down' in fl: sp['down']=True
            plate2(d,xsF[i],ph0,plw,sp,sz,rows_h=rowsH)
            if f.get('aimed'): ring_at(lay,xsF[i],int(gy),130,28)
            if f.get('hidden'): pass
            if 'stunned' in fl: stars(d,xsF[i],int(gy-fh*.95))
            if feetmode:
                tot=sum(38 for _ in sp['_chips'])+sum(mark_w(t)+8 for _,t in sp['_marks']); x=xsF[i]-tot//2; yy=int(gy+10)
                for e,b in sp['_chips']: icon(d,x,yy,e,b); x+=38
                for k,t in sp['_marks']: mark_tile(d,x,yy,k,t); x+=mark_w(t)+8
            if f.get('die') is not None:
                die3(d,xsF[i]-60,int(gy-30),54,face=str(f['die'])); d.text((xsF[i]-20,int(gy-30)),'Frappe %s'%f.get('dieblow',''),font=fp(20),fill=PAPER,anchor='lm',stroke_width=2,stroke_fill=(0,0,0))
            if f.get('float'): floattxt(d,xsF[i]+plw//2-20,ph0-4,*f['float'])
        if cfg.get('banner'):
            d.rectangle((0,top+PH+16,W,top+PH+16+44),fill=(8,8,12)); d.text((W//2,top+PH+38),cfg['banner'],font=fd(30),fill=PAPER,anchor='mm')
    cv.panel([(0,y),(W,y),(W,cut-s),(0,cut+s)],foesc)
    # the party
    ps=[dict(p) for p in party]; pw=224
    PHp=max(plate_h(p,pw) for p in ps)
    xsP={1:[540],2:[330,570]}[len(party)] if not cfg.get('lone_left') else [330]
    def partysc(lay,d,bb,poly):
        lay.paste(bgcrop(W,dtop-(cut-s),.34,dy=180),(0,cut-s)); floor(lay,0,0,W,dtop,cut+int((dtop-cut)*.35))
        lay.paste(L,(0,0),L) if cfg.get('aimline',True) else None
        d=ImageDraw.Draw(lay)
        hzp=dtop+10; availh=hzp-(cut+s)-PHp-24
        k=min(4.4,availh/(44*.74))
        for i,p in enumerate(party):
            im=(hero_img(46*k) if p['who']=='hero' else ally_img(46*k)); im=im.crop((0,0,im.width,int(im.height*(.74 if p['who']=='hero' else .70))))
            if p.get('down'): im=dim_sprite(im,'down')
            lay.paste(im,(int(xsP[i]-im.width/2),int(hzp-im.height)),im)
            sp=ps[i]
            if p.get('down'): sp['down']=True
            plate2(d,xsP[i],int(hzp-im.height-PHp-10),pw,sp,sz,rows_h=PHp-(58+40+40+8))
            if p.get('float'): floattxt(d,xsP[i]+pw//2-20,int(hzp-im.height-PHp-14),*p['float'])
            if p.get('down'): d.text((xsP[i],int(hzp-im.height//2)),'Hors combat',font=fd(26),fill=PAPER,anchor='mm',stroke_width=2,stroke_fill=(0,0,0))
    cv.panel([(0,cut+s),(W,cut-s),(W,dtop+6),(0,dtop+6)],partysc)
    sheetdraw(cv,cfg,dtop,Dh,L)
    bottom(cv,cfg)
    if cfg.get('popin'): popin(cv,cfg['popin'],top,dtop)
    return cv.im
def stars(d,cx,cy):
    for dx,dy in [(-26,0),(0,-10),(26,0)]:
        x=cx+dx;y=cy+dy; d.polygon([(x,y-9),(x+3,y-3),(x+9,y),(x+3,y+3),(x,y+9),(x-3,y+3),(x-9,y),(x-3,y-3)],fill=GOLDB,outline=INK)
def floattxt(d,x,y,t,col):
    d.text((x,y),t,font=fp(34),fill=col,anchor='mm',stroke_width=4,stroke_fill=(0,0,0))
def boss_img(n,h):
    im=Image.open(A+'visuals/boss_south/'+n+'.png').convert('RGBA'); im=im.crop(im.getbbox()); k=h/im.height
    return im.resize((max(1,int(im.width*k)),h),Image.NEAREST)
def glyph(d,cx,cy,g,col):
    if g=='cloud': d.ellipse((cx-18,cy-4,cx-2,cy+10),outline=col,width=3); d.ellipse((cx-10,cy-14,cx+8,cy+4),outline=col,width=3); d.ellipse((cx+2,cy-6,cx+18,cy+10),outline=col,width=3)
    elif g=='mount': d.polygon([(cx-20,cy+12),(cx-6,cy-12),(cx+4,cy+2),(cx+10,cy-6),(cx+22,cy+12)],outline=col,width=3)
    elif g=='flame': d.polygon([(cx,cy-16),(cx+12,cy+2),(cx+6,cy+14),(cx-6,cy+14),(cx-12,cy+2)],outline=col,width=3)
    elif g=='wave': 
        for k in (-8,2,12): d.arc((cx-20,cy+k-8,cx,cy+k+4),200,340,fill=col,width=3); d.arc((cx,cy+k-8,cx+20,cy+k+4),200,340,fill=col,width=3)
    elif g=='flag': d.line((cx-10,cy-16,cx-10,cy+16),fill=col,width=3); d.polygon([(cx-10,cy-16),(cx+14,cy-8),(cx-10,cy)],outline=col,width=3)
    elif g=='gavel': d.polygon([(cx-14,cy-14),(cx+4,cy-14),(cx+4,cy-2),(cx-14,cy-2)],outline=col,width=3); d.line((cx-4,cy,cx+14,cy+16),fill=col,width=4)
    elif g=='up': d.polygon([(cx-16,cy+10),(cx,cy-12),(cx+16,cy+10)],outline=col,width=3)
    elif g=='fog': 
        for k in (-8,0,8): d.line((cx-18,cy+k,cx+18,cy+k),fill=col,width=3)
    elif g=='hex': d.text((cx,cy),'M',font=fd(30),fill=col,anchor='mm')
    elif g=='sun': d.ellipse((cx-10,cy-10,cx+10,cy+10),outline=col,width=3); 
    elif g=='round': d.text((cx,cy),'⟳',font=fp(26),fill=col,anchor='mm')
